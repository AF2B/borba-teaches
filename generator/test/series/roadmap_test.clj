(ns series.roadmap-test
  "Checks that the roadmaps lead to every episode, and only to what exists."
  (:require
   [clojure.edn :as edn]
   [clojure.java.io :as io]
   [clojure.string :as str]
   [clojure.test :refer [deftest is]]
   [series.roadmap :as roadmap]))

(set! *warn-on-reflection* true)

(def ^:private roadmaps
  (edn/read-string (slurp "assets/roadmap.edn")))

(defn- numbers
  "The numbers of the episode folders of a language, in order."
  [language]
  (sort (keep #(some-> (re-find #"^\d+" %) parse-long)
              (.list (io/file (name language))))))

(defn- blank-episodes []
  (for [{:keys [language]} roadmaps
        number             (numbers language)]
    {:language language
     :number   number
     :lesson   {:title "T", :topic "T"}}))

(deftest zig-comes-first-then-lean-then-clojure
  (is (= [:zig :lean :clojure] (map :language roadmaps))))

(deftest every-episode-belongs-to-one-stage
  (doseq [{:keys [language stages]} roadmaps]
    (is (= (numbers language)
           (mapcat (fn [{[from to] :episodes}] (range from (inc to))) stages))
        (name language))))

(deftest every-stage-says-what-to-learn-and-when-it-is-learned
  (doseq [{:keys [stages later]} roadmaps
          stage                 (concat stages later)]
    (is (every? (comp not str/blank? stage) [:title :learn :ready]))))

(deftest every-page-links-to-its-episodes-once
  (let [episodes (blank-episodes)
        html     (roadmap/pages roadmaps episodes)]
    (is (= (count episodes) (count (re-seq #"<li><a href=\"#[a-z]+-\d+\"" html))))
    (doseq [{:keys [language]} roadmaps]
      (is (str/includes? html (str "<template id=\"" (name language) "\"")))
      (is (str/includes? html (str "id=\"" (name language) "-next\""))))))
