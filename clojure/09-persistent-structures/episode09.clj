(ns episode09
  "Values that never change, and why that is cheap.")

(def before
  "A small vector."
  [1 2 3])

(def after
  "The same vector with one more value."
  (conj before 4))

(def address
  "A map that two orders share."
  {:city "Recife"})

(def first-order
  "An order."
  {:id 1, :address address})

(def second-order
  "The same order with another id."
  (assoc first-order :id 2))

(defn squares
  "The squares of the first numbers, built in a local transient.
  - amount: how many numbers"
  [amount]
  (loop [number 0
         result (transient [])]
    (if (< number amount)
      (recur (inc number) (conj! result (* number number)))
      (persistent! result))))

(defn -main
  "Shows that the old value stays."
  []
  (println before after)
  (println "same address object:"
           (identical? (:address first-order) (:address second-order)))
  (println (squares 5)))
