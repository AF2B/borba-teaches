(ns series.transcript
  "Runs the examples of an episode in the real tools and keeps the answers."
  (:require
   [clojure.data.json :as json]
   [clojure.string :as str])
  (:import
   (java.io File)
   (java.util.concurrent TimeUnit)))

(set! *warn-on-reflection* true)

(def ^:private limit-seconds
  "An endless example must not stop the build forever."
  120)

(def ^:private clojure-project
  "Every episode is on the class path of this project, so they all run here."
  "clojure")

(def ^:private marker
  "The line that separates commands, and answers. session.clj has the same."
  "@@next@@\n")

(defn- run
  "Runs a program.
  - folder: where it runs
  - command: the program and its arguments
  - typed: what goes to its standard input
  Returns {:ok printed}, or {:error sentence} when it takes too long."
  [folder command typed]
  (let [process (-> (ProcessBuilder. ^java.util.List command)
                    (.directory (File. ^String folder))
                    (.redirectErrorStream true)
                    .start)
        printed (future (slurp (.getInputStream process)))]
    (with-open [input (.getOutputStream process)]
      (.write input (.getBytes ^String typed "UTF-8")))
    (if (.waitFor process limit-seconds TimeUnit/SECONDS)
      {:ok (str/trimr @printed)}
      (do (.destroyForcibly process)
          {:error (str "took too long: " (str/join " " command))}))))

(defn- namespace-of [file]
  (str/replace file #"\.clj$" ""))

;; Clojure -------------------------------------------------------------------

(defn- clean
  "Hides memory addresses, which change at every run, so that two builds of the
  same lessons give the same page."
  [printed]
  (-> printed
      (str/replace #"0x[0-9a-f]+ " "0x... ")
      (str/replace #"@[0-9a-f]{6,8}\"" "@...\"")
      (str/replace #"^\n+" "")
      str/trimr))

(defn- ask-clojure [{:keys [file]} commands]
  (let [typed (str/join marker (map #(str (:input %) "\n") commands))
        {:keys [ok] :as result}
        (run clojure-project
             ["clojure" "-M" "../generator/session.clj" (namespace-of file)]
             typed)]
    (cond
      (:error result)                      result
      (not (str/starts-with? ok marker)) {:error ok}
      :else
      {:ok (for [answer (rest (str/split (str ok "\n") (re-pattern marker) -1))
                 :let   [[status printed] (str/split answer #"\n" 2)]]
             {:failed? (= "failed" status)
              :printed (clean (or printed ""))})})))

;; Lean ----------------------------------------------------------------------

(defn- messages
  "Reads what Lean says, one JSON object per line."
  [printed]
  (let [lines (remove str/blank? (str/split-lines printed))]
    (if-let [unexpected (first (remove #(str/starts-with? % "{") lines))]
      {:error unexpected}
      {:ok (for [line lines
                 :let [{:strs [pos severity data]} (json/read-str line)]]
             {:line     (pos "line")
              :error?   (= "error" severity)
              :content  (str/trimr data)})})))

(defn- ask-lean
  "Puts the commands after the episode in one file and tells the answers apart by
  their line numbers."
  [{:keys [folder source]} commands]
  (let [line-count #(count (str/split-lines %))
        starts     (reductions + (inc (line-count source))
                               (map (comp line-count :input) commands))
        typed      (str (str/trim-newline source)
                        "\n"
                        (str/join "\n" (map :input commands))
                        "\n")
        result     (run folder ["lean" "--json" "--stdin"] typed)
        found      (if (:error result) result (messages (:ok result)))]
    (if (:error found)
      found
      {:ok (for [[start end] (partition 2 1 starts)
                 :let [mine (filter #(<= start (:line %) (dec end))
                                    (:ok found))]]
             {:failed? (boolean (some :error? mine))
              :printed (str/join "\n" (map :content mine))})})))

;; Both ----------------------------------------------------------------------

(defn- mismatch
  "Says when a command fails without being expected to, or the opposite."
  [{:keys [input must-fail?]} {:keys [failed? printed]}]
  (when (not= must-fail? failed?)
    (str "unexpected result of '" input "':\n" printed)))

(defn answers
  "Runs the commands in order, in one session that has the episode loaded.
  - episode: a map with :language, :folder, :file and :source
  - commands: what the lesson types
  Returns {:ok answer-by-line}, or {:error sentence}."
  [{:keys [language] :as episode} commands]
  (if (empty? commands)
    {:ok {}}
    (let [{:keys [ok error]} (case language
                               :clojure (ask-clojure episode commands)
                               :lean    (ask-lean episode commands))]
      (cond
        error
        {:error error}

        (not= (count ok) (count commands))
        {:error (str "expected " (count commands) " answers, got " (count ok))}

        :else
        (if-let [mistakes (seq (keep identity (map mismatch commands ok)))]
          {:error (str/join "\n" mistakes)}
          {:ok (zipmap (map :line commands) (map :printed ok))})))))

(defn output
  "Runs a whole episode, as a reader would.
  - episode: a map with :language, :folder and :file
  Returns {:ok printed}, or {:error sentence}."
  [{:keys [language folder file]}]
  (case language
    :clojure
    (run clojure-project ["clojure" "-M" "-m" (namespace-of file)] "")

    :lean
    (let [result (run folder ["lean" "--json" "-DwarningAsError=true" file] "")
          found  (if (:error result) result (messages (:ok result)))]
      (if-let [failed (or (:error found)
                          (:content (first (filter :error? (:ok found)))))]
        {:error failed}
        {:ok (str/join "\n" (map :content (:ok found)))}))))
