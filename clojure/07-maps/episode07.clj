(ns episode07
  "Maps: values found by key.")

(def order
  "An order, as plain data."
  {:customer "Ana"
   :items    2
   :total    2500
   :address  {:city "Recife"
              :zip  "50000"}})

(defn add-item
  "Returns the order with one more item.
  - current: an order
  - cents: the price of the item"
  [current cents]
  (-> current
      (update :items inc)
      (update :total + cents)))

(defn move-to
  "Returns the order with another city.
  - current: an order
  - city: the new city"
  [current city]
  (assoc-in current [:address :city] city))

(defn receipt
  "Describes an order.
  - current: an order"
  [current]
  (str (:customer current) ": " (:total current) " cents"))

(defn -main
  "Shows that changing a map makes another one."
  []
  (println (receipt order))
  (println (receipt (add-item order 300)))
  (println (get-in (move-to order "Natal") [:address :city]))
  (println (receipt order)))
