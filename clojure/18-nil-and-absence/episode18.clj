(ns episode18
  "Values that may be missing."
  (:require
   [clojure.string :as str]))

(def prices
  "Prices in cents by product. The gift has a known absence of price."
  {:coffee 1250
   :bread  300
   :gift   nil})

(defn price-tag
  "Describes the price of a product.
  - product: a keyword"
  [product]
  (if-let [cents (prices product)]
    (str (name product) " costs " cents)
    (str "no price for " (name product))))

(defn city-initial
  "The first letter of the city of an order, or nil.
  - order: a map that may have :address with :city"
  [order]
  (some-> order :address :city str/upper-case (subs 0 1)))

(defn price-status
  "Tells a missing product from one without a price.
  - product: a keyword"
  [product]
  (let [cents (get prices product ::unknown)]
    (cond
      (= ::unknown cents) :unknown-product
      (nil? cents)        :no-price
      :else               :has-price)))

(defn visit
  "Counts one more visit to a page.
  - visits: a map from page to amount
  - page: a keyword"
  [visits page]
  (update visits page (fnil inc 0)))

(defn -main
  "Shows each way to handle absence."
  []
  (println (map price-tag [:coffee :tea]))
  (println (map city-initial [{:address {:city "recife"}} {}]))
  (println (map price-status [:coffee :gift :tea]))
  (println (-> {} (visit :home) (visit :home) (visit :about))))
