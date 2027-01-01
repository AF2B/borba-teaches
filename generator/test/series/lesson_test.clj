(ns series.lesson-test
  "Checks how the text of an episode is read."
  (:require
   [clojure.string :as str]
   [clojure.test :refer [deftest is testing]]
   [clojure.test.check.clojure-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]
   [series.lesson :as lesson]
   [series.snippet :as snippet]))

(defn- lesson-with [body]
  (lesson/parse (str "# Title\ntopic: Topic\n> Summary\n\n" body)))

(deftest refuses-what-it-cannot-read
  (is (= ["block without an end: run"]
         (lesson/problems (lesson-with ":::run\n1 + 1"))))
  (is (= ["unknown block: table"]
         (lesson/problems (lesson-with ":::table\na\n:::"))))
  (is (seq (lesson/problems (lesson/parse "no title")))))

(deftest reads-commands-in-order
  (let [commands (lesson/all-commands
                  (lesson-with (str "<<<\n:::run\n(inc 1)\n!(inc nil)\n:::\n---\n"
                                    ":::run\n(let [a 1]\n  a)\n(inc 1)\n:::\n>>>")))]
    (is (= ["(inc 1)" "(inc nil)" "(let [a 1]\n  a)" "(inc 1)"]
           (map :input commands)))
    (is (= [false true false false] (map :must-fail? commands)))
    (testing "two equal commands stay apart"
      (is (apply distinct? (map :line commands))))))

(def ^:private cell
  "Text with the symbols that code uses, a bar without spaces included."
  (gen/fmap (fn [[letter symbols]] (str letter (str/join symbols)))
            (gen/tuple gen/char-alpha
                       (gen/vector (gen/elements "abc|()<-:=+*") 0 20))))

(defspec reads-back-every-row-of-a-table 100
  (prop/for-all [rows (gen/vector (gen/tuple cell cell) 1 8)]
                (let [body (str ":::read\n"
                                (str/join "\n" (map #(str/join " | " %) rows))
                                "\n:::")]
                  (= (for [[code meaning] rows] {:code code, :meaning meaning})
                     (-> (lesson-with body) :blocks first :rows)))))

(def ^:private sample
  (str ";; Two times.\n(defn twice\n  \"Doubles.\"\n  [number]\n  (* number 2))\n\n"
       "(def other\n  \"A number.\n  Nothing else.\"\n  1)\n\n"
       "(def city\n  \"Recife\")\n"))

(deftest finds-a-declaration
  (testing "without its comment and its docstring"
    (is (= "(defn twice\n  [number]\n  (* number 2))"
           (snippet/find-declaration sample "twice")))
    (is (= "(def other\n  1)" (snippet/find-declaration sample "other"))))
  (testing "a value that is a string stays"
    (is (= "(def city\n  \"Recife\")"
           (snippet/find-declaration sample "city"))))
  (testing "a longer name is not a match"
    (is (nil? (snippet/find-declaration sample "twi"))))
  (testing "a Lean theorem below its attribute"
    (is (= "@[simp]\ntheorem one : 1 = 1 := rfl"
           (snippet/find-declaration
            "/-- Text. -/\n@[simp]\ntheorem one : 1 = 1 := rfl\n" "one")))))
