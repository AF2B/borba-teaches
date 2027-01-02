(ns series.main
  "Builds the site: reads the episodes, runs their examples, checks the drawings
  and writes one HTML file for each human language, and the README.md of each
  episode. With folders as arguments, it only checks those."
  (:require
   [clojure.edn :as edn]
   [clojure.java.io :as io]
   [clojure.string :as str]
   [series.lesson :as lesson]
   [series.locale :as locale]
   [series.page :as page]
   [series.roadmap :as roadmap]
   [series.signpost :as signpost]
   [series.snippet :as snippet]
   [series.transcript :as transcript])
  (:import
   (java.io File)
   (java.util.concurrent Callable ExecutorService Executors Future)))

(set! *warn-on-reflection* true)

(def ^:private tools-at-once
  "Each episode starts a compiler or a JVM, which uses about half a gigabyte."
  6)

(def ^:private extension
  {:clojure ".clj"
   :lean    ".lean"
   :zig     ".zig"})

(defn- episode-folders
  "Every folder of a language whose name starts with a number, in order."
  [language]
  (for [folder (sort (.list (io/file (name language))))
        :when  (re-find #"^\d" folder)]
    {:language language
     :number   (parse-long (re-find #"^\d+" folder))
     :folder   (str (name language) "/" folder)}))

(defn- other-files
  "Everything below the folder of an episode, by path."
  [folder]
  (let [root (.toPath (io/file folder))]
    (into {}
          (for [^File file (file-seq (io/file folder))
                :when      (.isFile file)]
            [(str (.relativize root (.toPath file))) (slurp file)]))))

(defn- wanted-names
  "The declarations that a lesson shows."
  [lesson]
  (->> (tree-seq coll? seq lesson)
       (filter map?)
       (mapcat #(cons (:declaration %) (when (= :code (:type %)) (:names %))))
       (remove nil?)
       distinct))

(defn- missing-parts
  "Names and files that a lesson shows and the episode does not have."
  [lesson declarations files]
  (concat
   (for [[wanted code] declarations, :when (nil? code)]
     (str "no declaration called " wanted))
   (for [{:keys [path] :as block} (filter map? (tree-seq coll? seq lesson))
         :when (and (= :file (:type block)) (not (files path)))]
     (str "no file called " path))))

(defn- run-episode [episode]
  (let [answered (transcript/answers episode
                                     (lesson/all-commands
                                      (locale/original (:lessons episode))))
        printed  (transcript/output episode)
        mistakes (keep :error [answered printed])]
    (if (seq mistakes)
      {:folder (:folder episode), :problems mistakes}
      (assoc episode :answers (:ok answered) :printed (:ok printed)))))

(defn- main-file?
  "Whether a file is the one the episode is about, such as episode07.zig."
  [language path]
  (and (str/starts-with? (str/lower-case path) "episode")
       (str/ends-with? path (extension language))))

(defn- find-in-any
  "Looks for a declaration in the main file, and then in the files beside it.
  - finds: how to look for a declaration in one source
  - language: the language of the episode
  - main: the path of the main file
  - files: the content of each file, by path
  - wanted: the name of the declaration"
  [finds language main files wanted]
  (let [beside (->> (keys (dissoc files main))
                    (filter #(str/ends-with? % (extension language)))
                    sort)]
    (some #(finds (files %) wanted) (cons main beside))))

(defn- read-lessons
  "The lesson of an episode in every human language, by locale. A file that does
  not exist gives no lesson."
  [files]
  (into {}
        (for [one   locale/locales
              :let  [text (files (locale/lesson-file one))]
              :when text]
          [one (lesson/parse text)])))

(defn- lesson-problems
  "The mistakes of each lesson, and the places where a translation left the
  original."
  [lessons]
  (let [original (locale/original lessons)]
    (for [[one lesson] lessons
          problem      (or (seq (lesson/problems lesson))
                           (locale/differences original lesson))]
      (str (locale/lesson-file one) ": " problem))))

(defn- read-episode
  "Reads, checks and runs one episode. Returns it, or a map with :problems."
  [{:keys [language folder] :as found}]
  (let [files   (other-files folder)
        sources (filter #(main-file? language %) (keys files))
        lessons (read-lessons files)]
    (if-not (and (= (count locale/locales) (count lessons))
                 (= 1 (count sources)))
      {:folder   folder
       :problems ["expected one source file and a lesson in each language"]}
      (let [file         (first sources)
            source       (files file)
            original     (locale/original lessons)
            finds        (if (= :zig language)
                           snippet/find-zig-declaration
                           snippet/find-declaration)
            declarations (into {}
                               (map (juxt identity
                                          #(find-in-any finds
                                                        language
                                                        file
                                                        files
                                                        %)))
                               (wanted-names original))
            problems     (concat (lesson-problems lessons)
                                 (missing-parts original declarations files))]
        (if (seq problems)
          {:folder folder, :problems problems}
          (run-episode (assoc found
                              :file file
                              :source source
                              :files files
                              :lessons lessons
                              :declarations declarations)))))))

(defn- in-parallel
  "Like mapv, with a limited number of calls at the same time."
  [work items]
  (with-open [^ExecutorService pool (Executors/newFixedThreadPool tools-at-once)]
    (let [tasks (mapv (fn [item] ^Callable (fn [] (work item))) items)]
      (mapv #(.get ^Future %) (.invokeAll pool tasks)))))

(defn- in-language
  "The episodes as one human language shows them."
  [one words episodes]
  (for [{:keys [lessons] :as episode} episodes]
    (assoc episode :lesson (lessons one) :words words)))

(defn- write-site [one every-episode]
  (let [shared   #(slurp (str "assets/" %))
        own      #(shared (str (name one) "/" %))
        words    (edn/read-string (own "words.edn"))
        episodes (in-language one words every-episode)
        html     (page/site {:shell    (shared "shell.html")
                             :style    (shared "style.css")
                             :player   (shared "player.js")
                             :home     (own "home.html")
                             :showcase (page/showcase words episodes)
                             :roadmap  (roadmap/pages
                                        words
                                        (edn/read-string (own "roadmap.edn"))
                                        episodes)}
                            words
                            episodes)
        target   (str "site/" (locale/folder one) "index.html")]
    (io/make-parents target)
    (spit target html)
    (println (str target ":")
             (count episodes) "episodes,"
             (quot (count html) 1000) "kB")))

(defn- write-signposts [episodes]
  (doseq [{:keys [folder] :as episode} episodes]
    (spit (str folder "/README.md") (signpost/text episode))))

(defn -main
  "Builds the site, or only checks some episodes.
  - wanted: folders such as lean/01-names-and-functions. None means all"
  [& wanted]
  (let [every    (mapcat episode-folders [:zig :lean :clojure])
        folders  (if wanted
                   (filter (comp (set wanted) :folder) every)
                   every)
        episodes (in-parallel read-episode folders)
        failed   (filter :problems episodes)]
    (doseq [{:keys [folder problems]} failed]
      (binding [*out* *err*]
        (println (str folder ": " (str/join "\n  " problems)))))
    (when (and (empty? failed) (nil? wanted))
      (write-signposts episodes)
      (doseq [one locale/locales]
        (write-site one episodes)))
    (shutdown-agents)
    (System/exit (if (seq failed) 1 0))))
