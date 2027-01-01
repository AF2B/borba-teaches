(ns episode04
  "Choosing between values.")

(defn shipping
  "The shipping price: free from 10000 cents on.
  - cents: the total of the order"
  [cents]
  (if (>= cents 10000) 0 1500))

(defn discount-percent
  "The discount for a total.
  - cents: the total of the order"
  [cents]
  (cond
    (>= cents 50000) 15
    (>= cents 20000) 10
    (>= cents 10000) 5
    :else            0))

(defn day-kind
  "Says if a day is for work.
  - day: a keyword such as :monday"
  [day]
  (case day
    (:saturday :sunday)                              :weekend
    (:monday :tuesday :wednesday :thursday :friday) :workday))

(defn warning
  "A warning for a low stock, or nil.
  - amount: how many items are left"
  [amount]
  (when (< amount 5)
    (str "only " amount " left")))

(defn display-name
  "The nickname, or the name when there is none.
  - person: a map with :name and maybe :nickname"
  [person]
  (or (:nickname person) (:name person)))

(defn -main
  "Shows each way to decide."
  []
  (println (map shipping [5000 12000]))
  (println (map discount-percent [100 10000 25000 90000]))
  (println (map day-kind [:monday :sunday]))
  (println (map warning [3 50]))
  (println (display-name {:name "Ana", :nickname "Aninha"})))
