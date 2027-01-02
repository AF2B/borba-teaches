(ns series.signpost-test
  "Checks that every episode folder sends its visitor to the right page."
  (:require
   [clojure.java.io :as io]
   [clojure.string :as str]
   [clojure.test :refer [deftest is]]
   [series.lesson :as lesson]
   [series.signpost :as signpost]))

(set! *warn-on-reflection* true)

(def ^:private episode-count
  {:clojure 30, :lean 30, :zig 49})

(defn- episodes
  "What a signpost needs to know about each episode of a language."
  [language extension]
  (for [folder (sort (.list (io/file (name language))))
        :when  (re-find #"^\d" folder)
        :let   [path   (str (name language) "/" folder)
                number (re-find #"^\d+" folder)]]
    {:language language
     :number   (parse-long number)
     :folder   path
     :file     (first (filter #(str/ends-with? % (str number extension))
                              (.list (io/file path))))
     :lessons  {:en (lesson/parse (slurp (str path "/lesson.txt")))}}))

(deftest points-to-the-page-of-the-episode
  (let [text (signpost/text {:language :lean
                             :number   7
                             :file     "Episode07.lean"
                             :lessons  {:en {:title "T", :lede "L"}}})]
    (doseq [place ["#lean-07" "pt-BR/#lean-07"]]
      (is (str/includes? text (str "(https://af2b.github.io/borba-teaches/"
                                   place ")"))))))

(deftest every-folder-has-its-signpost-up-to-date
  (doseq [[language extension] {:clojure ".clj", :lean ".lean", :zig ".zig"}
          :let                 [found (episodes language extension)]]
    (is (= (episode-count language) (count found)))
    (doseq [{:keys [folder] :as episode} found
            :let                         [readme (io/file folder "README.md")]]
      (is (= (signpost/text episode) (when (.exists readme) (slurp readme)))
          (str folder ": run `make build`")))))
