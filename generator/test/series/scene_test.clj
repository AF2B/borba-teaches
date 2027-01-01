(ns series.scene-test
  "Checks that a confusing drawing is refused."
  (:require
   [clojure.string :as str]
   [clojure.test :refer [are deftest is]]
   [clojure.test.check.clojure-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]
   [series.lesson :as lesson]
   [series.scene :as scene]))

(defn- problems-of
  "Goes through a lesson, because that is where unreadable parts are collected."
  [& body]
  (lesson/problems
   (lesson/parse
    (str "# Title\ntopic: Topic\n> Summary\n:::scene 200 Test\n"
         (str/join "\n" body)
         "\n:::\n"))))

(deftest accepts-elements-that-do-not-touch
  (is (empty? (problems-of "tag a 80 60 one"
                           "tag b 300 60 two"
                           "step Start | Nothing."))))

(deftest refuses-a-confusing-drawing
  (are [expected body] (some #(str/includes? % expected)
                             (apply problems-of body))
    "covers"
    ["tag a 80 60 one" "tag b 90 60 two" "step Start | Nothing."]

    "leaves the drawing"
    ["tag a 470 60 one" "step Start | Nothing."]

    "crosses"
    ["tag a 240 60 one" "arrow x 80,60 400,60" "step Start | Nothing."]

    "cuts"
    ["frame a 20 20 100 60 box" "tag b 120 50 two" "step Start | Nothing."]

    "no element called b"
    ["tag a 80 60 one" "step Show | Something." "  show b"]

    "unknown colour: grey"
    ["tag a 80 60 one :grey" "step Start | Nothing."]

    "has no steps"
    ["tag a 80 60 one"]

    "a step has no text"
    ["tag a 80 60 one" "step"]))

(deftest sees-what-only-happens-in-a-later-step
  (is (= ["Test: Move (1): a covers b"]
         (problems-of "tag a 80 60 one"
                      "tag b 300 60 two"
                      "step Move | It lands on the other."
                      "  a @ 300 60"))))

(deftest a-keyword-is-text-when-a-colour-follows
  (is (= [":paid" :blue]
         ((juxt :text :tone)
          (first (:shapes (scene/parse "200 Test"
                                       ["tag a 80 60 :paid :blue"])))))))

(defspec reads-the-place-of-every-element 100
  (let [coordinate (gen/choose 0 480)]
    (prop/for-all [places (gen/vector (gen/tuple coordinate coordinate) 1 10)]
                  (let [lines (map-indexed (fn [index [x y]]
                                             (str "tag t" index " " x " " y " word"))
                                           places)]
                    (= places (map :point (:shapes (scene/parse "200 Test" lines))))))))
