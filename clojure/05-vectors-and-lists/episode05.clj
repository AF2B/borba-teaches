(ns episode05
  "Vectors and lists.")

(def prices
  "Prices in cents."
  [1250 300 990])

(def queue
  "A list: cheap to change at the front."
  '(1250 300 990))

(defn add-price
  "Returns a new vector with one more price.
  - price: in cents"
  [price]
  (conj prices price))

(defn second-price
  "The second price, or nil when there is none.
  - all-prices: a vector of prices"
  [all-prices]
  (get all-prices 1))

(defn without-first
  "Every price but the first, still as a vector.
  - all-prices: a vector with at least one price"
  [all-prices]
  (subvec all-prices 1))

(defn -main
  "Shows where each collection grows."
  []
  (println "vector:" (conj prices 500))
  (println "list:  " (conj queue 500))
  (println "before:" prices)
  (println "second:" (second-price prices)))
