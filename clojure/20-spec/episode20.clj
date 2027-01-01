(ns episode20
  "Describing data and checking it at the door."
  (:require
   [clojure.spec.alpha :as s]
   [clojure.string :as str]))

(s/def ::id pos-int?)

(s/def ::customer (s/and string? (complement str/blank?)))

(s/def ::percent (s/int-in 0 101))

(s/def ::status #{:open :paid :shipped})

(s/def ::item (s/keys :req-un [::name ::cents]))

(s/def ::name string?)

(s/def ::cents nat-int?)

(s/def ::items (s/coll-of ::item :min-count 1))

(s/def ::order
  (s/keys :req-un [::id ::customer ::items]
          :opt-un [::status]))

(s/def ::contact
  (s/or :phone pos-int?
        :email (s/and string? #(str/includes? % "@"))))

(def good-order
  "An order that follows every rule."
  {:id       7
   :customer "Ana"
   :items    [{:name "coffee", :cents 1250}]})

(def bad-order
  "An order with two mistakes."
  {:id       7
   :customer " "
   :items    [{:name "coffee", :cents -5}]})

(defn accept-order
  "Checks an order that comes from outside.
  - order: any data
  Returns {:ok order}, or {:error ...} with the path of each problem."
  [order]
  (if (s/valid? ::order order)
    {:ok order}
    {:error {:type  :order/invalid
             :paths (map :in (::s/problems (s/explain-data ::order order)))}}))

(defn -main
  "Checks a good and a bad order."
  []
  (println (accept-order good-order))
  (println (accept-order bad-order)))
