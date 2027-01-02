(ns series.locale-test
  "Checks that every episode exists in both human languages, and that a
  translation that left the original is noticed."
  (:require
   [clojure.java.io :as io]
   [clojure.string :as str]
   [clojure.test :refer [deftest is testing]]
   [series.lesson :as lesson]
   [series.locale :as locale]))

(set! *warn-on-reflection* true)

(def ^:private episode-folders
  (for [language ["zig" "lean" "clojure"]
        folder   (sort (.list (io/file language)))
        :when    (re-find #"^\d" folder)]
    (str language "/" folder "/")))

(defn- read-lesson [folder one]
  (lesson/parse (slurp (str folder (locale/lesson-file one)))))

(deftest every-lesson-has-a-faithful-translation
  (is (= 109 (count episode-folders)))
  (doseq [folder episode-folders
          :let   [original (read-lesson folder :en)]]
    (is (= [] (vec (locale/differences original
                                       (read-lesson folder :pt-BR))))
        folder)))

(deftest a-translation-that-left-the-original-is-noticed
  (let [folder   "clojure/01-names-and-functions/"
        text     (slurp (str folder "lesson.pt-BR.txt"))
        original (read-lesson folder :en)
        changed  (fn [place other-text]
                   (locale/differences
                    original
                    (lesson/parse
                     (str/replace-first text place other-text))))]
    (testing "a command that changed"
      (is (seq (changed #"(?m)^\(twice 5\)$" "(twice 6)"))))
    (testing "a step that is missing"
      (is (seq (changed #"(?m)^step .*\n" ""))))))
