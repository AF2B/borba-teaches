(ns episode23
  "State that changes in a controlled way.")

(defn new-stock
  "A place that holds the current stock.
  - amounts: a map from product to amount"
  [amounts]
  (atom amounts
        :validator (fn [current] (every? nat-int? (vals current)))))

(defn take-one
  "Returns the stock with one item less. It is a pure function.
  - amounts: a map from product to amount
  - product: a keyword"
  [amounts product]
  (update amounts product dec))

(defn sell!
  "Sells one item and returns the new stock.
  - stock: the atom
  - product: a keyword"
  [stock product]
  (swap! stock take-one product))

(defn count-in-parallel
  "Adds one many times, from many threads, and returns the total.
  - threads: how many threads
  - times: how many times each one adds"
  [threads times]
  (let [counter (atom 0)
        workers (doall (repeatedly threads
                                   #(future
                                      (dotimes [_ times]
                                        (swap! counter inc)))))]
    (run! deref workers)
    @counter))

(defn -main
  "Sells some items and counts from many threads."
  []
  (let [stock (new-stock {:coffee 2, :tea 5})]
    (println (sell! stock :coffee))
    (println (sell! stock :tea))
    (println "now:" @stock))
  (println "counted:" (count-in-parallel 8 10000))
  (shutdown-agents))
