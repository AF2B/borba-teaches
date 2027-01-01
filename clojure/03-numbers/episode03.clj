(ns episode03
  "Numbers and arithmetic.")

(def box-size
  "How many items fit in one box."
  6)

(defn full-boxes
  "How many boxes the items fill.
  - items: how many items there are"
  [items]
  (quot items box-size))

(defn leftover
  "How many items stay out of a full box.
  - items: how many items there are"
  [items]
  (rem items box-size))

(defn average
  "The average as a number with a point.
  - total: the sum
  - amount: how many were added, never zero"
  [total amount]
  (double (/ total amount)))

(defn discount
  "The discount in cents, rounded down.
  - cents: the price in cents
  - percent: from 0 to 100"
  [cents percent]
  (quot (* cents percent) 100))

(defn -main
  "Shows the arithmetic of whole numbers."
  []
  (println "boxes:" (full-boxes 20) "left:" (leftover 20))
  (println "exact:" (/ 7 2) "double:" (average 7 2))
  (println "discount:" (discount 999 10)))
