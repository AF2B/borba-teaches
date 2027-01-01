(ns episode08
  "Sets: is it here or not?"
  (:require
   [clojure.set :as set]))

(def paid-statuses
  "The statuses of an order that was paid."
  #{:paid :shipped :delivered})

(defn paid?
  "Says if an order was paid.
  - order: a map with :status"
  [order]
  (contains? paid-statuses (:status order)))

(defn missing-items
  "What was asked for and is not in stock.
  - wanted: a set of items
  - stock: a set of items"
  [wanted stock]
  (set/difference wanted stock))

(defn repeated?
  "Says if a collection has the same value twice.
  - values: any collection"
  [values]
  (not= (count values) (count (set values))))

(defn -main
  "Shows what a set answers."
  []
  (println (map paid? [{:status :paid} {:status :open}]))
  (println (missing-items #{:tea :coffee} #{:coffee :bread}))
  (println (map repeated? [[1 2 3] [1 2 1]])))
