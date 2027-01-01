(ns shop.price-test
  "Checks the prices of the shop."
  (:require
   [clojure.test :refer [are deftest]]
   [clojure.test.check.clojure-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]
   [shop.price :as price]))

(deftest reads-only-the-right-form
  (are [expected text] (= expected (price/parse text))
    1250 "12.50"
    5    "0.05"
    nil  "12.5"
    nil  "-1.00"
    nil  ""))

(defspec what-is-written-is-read-back 100
  (prop/for-all [cents gen/nat]
                (= cents (price/parse (price/render cents)))))
