(ns episode29
  "Checking that the code does what it promises."
  (:require
   [clojure.test :as test :refer [are deftest is testing]]
   [clojure.test.check :as check]
   [clojure.test.check.clojure-test :as check-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]))

(defn split-wrong
  "Splits a bill and loses cents. It is here to be caught.
  - cents: the total
  - people: how many, at least one"
  [cents people]
  (repeat people (quot cents people)))

(defn split-bill
  "Splits a bill. The first people pay the cents that are left over.
  - cents: the total
  - people: how many, at least one"
  [cents people]
  (let [share (quot cents people)
        extra (rem cents people)]
    (concat (repeat extra (inc share))
            (repeat (- people extra) share))))

(deftest splits-known-bills
  (testing "when the division is exact"
    (is (= [50 50] (split-bill 100 2))))
  (testing "when some cents are left over"
    (is (= [34 33 33] (split-bill 100 3)))))

(deftest every-person-has-a-share
  (are [cents people] (= people (count (split-bill cents people)))
    100 3
    0   4
    2   5))

(defn parts-sum-to-the-whole
  "The rule that every way to split must follow.
  - split: the function to check"
  [split]
  (prop/for-all [cents  gen/nat
                 people (gen/choose 1 20)]
                (= cents (reduce + (split cents people)))))

(defspec no-cent-is-lost 200
  (parts-sum-to-the-whole split-bill))

(defspec shares-differ-by-one-cent-at-most 200
  (prop/for-all [cents  gen/nat
                 people (gen/choose 1 20)]
                (let [shares (split-bill cents people)]
                  (<= (- (apply max shares) (apply min shares)) 1))))

(defn smallest-failure
  "The simplest cents and people that break the rule, or nil.
  - split: the function to check"
  [split]
  (-> (check/quick-check 200 (parts-sum-to-the-whole split) :seed 7)
      :shrunk
      :smallest))

(defn -main
  "Runs every test of this file."
  []
  ;; Without this, each property also prints how long it took.
  (binding [check-test/*report-completion* false]
    (test/run-tests 'episode29)))
