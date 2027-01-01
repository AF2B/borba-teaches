(ns episode02
  "Values and their types.")

(def order
  "One value of each common kind."
  {:quantity 2
   :weight   0.5
   :share    1/3
   :city     "Recife"
   :grade    \A
   :paid?    true
   :coupon   nil
   :status   :order/shipped})

(defn kind
  "Says what kind of value it is.
  - value: anything"
  [value]
  (cond
    (nil? value)     "nothing"
    (number? value)  "number"
    (string? value)  "text"
    (keyword? value) "keyword"
    :else            "something else"))

(defn add-tax
  "Adds a tax of 5 to a price.
  - price: a number"
  [price]
  (+ price 5))

(defn -main
  "Prints the type of each value."
  []
  (doseq [[field value] order]
    (println field "->" (pr-str value) (type value)))
  (println (map kind [nil 42 "oi" :paid [1 2]])))
