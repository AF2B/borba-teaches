(ns series.roadmap-test
  "Checks that the roadmaps lead to every episode, and only to what exists."
  (:require
   [clojure.edn :as edn]
   [clojure.java.io :as io]
   [clojure.string :as str]
   [clojure.test :refer [deftest is]]
   [series.locale :as locale]
   [series.roadmap :as roadmap]))

(set! *warn-on-reflection* true)

(defn- own-file
  "What a human language has in one of its files."
  [one file-name]
  (edn/read-string (slurp (str "assets/" (name one) "/" file-name))))

(def ^:private original
  (own-file (first locale/locales) "roadmap.edn"))

(defn- shape
  "What a translation of the roadmaps must keep."
  [roadmaps]
  (for [{:keys [language stages later]} roadmaps]
    [language
     (map (juxt :episodes (comp set keys)) stages)
     (map (comp set keys) later)]))

(defn- addresses [roadmaps]
  (re-seq #"\]\([^)]+\)" (pr-str roadmaps)))

(defn- numbers
  "The numbers of the episode folders of a language, in order."
  [language]
  (sort (keep #(some-> (re-find #"^\d+" %) parse-long)
              (.list (io/file (name language))))))

(defn- blank-episodes []
  (for [{:keys [language]} original
        number             (numbers language)]
    {:language language
     :number   number
     :lesson   {:title "T", :topic "T"}}))

(deftest zig-comes-first-then-lean-then-clojure
  (is (= [:zig :lean :clojure] (map :language original))))

(deftest every-episode-belongs-to-one-stage
  (doseq [{:keys [language stages]} original]
    (is (= (numbers language)
           (mapcat (fn [{[from to] :episodes}] (range from (inc to))) stages))
        (name language))))

(deftest both-languages-have-the-same-path
  (doseq [one  locale/locales
          :let [translation (own-file one "roadmap.edn")]]
    (is (= (shape original) (shape translation)))
    (is (= (addresses original) (addresses translation)))))

(deftest every-stage-says-what-to-learn-and-when-it-is-learned
  (doseq [one                   locale/locales
          {:keys [stages later]} (own-file one "roadmap.edn")
          stage                 (concat stages later)]
    (is (every? (comp not str/blank? stage) [:title :learn :ready]))))

(deftest every-page-links-to-its-episodes-once
  (doseq [one  locale/locales
          :let [episodes (blank-episodes)
                html     (roadmap/pages (own-file one "words.edn")
                                        (own-file one "roadmap.edn")
                                        episodes)]]
    (is (= (count episodes)
           (count (re-seq #"<li><a href=\"#[a-z]+-\d+\"" html))))
    (doseq [{:keys [language]} original]
      (is (str/includes? html (str "<template id=\"" (name language) "\"")))
      (is (str/includes? html (str "id=\"" (name language) "-next\""))))))
