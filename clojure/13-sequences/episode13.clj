(ns episode13
  "One way to walk through any collection.")

(defn second-item
  "The second item of anything that can be walked through.
  - values: a collection, a text or nil"
  [values]
  (first (rest values)))

(defn describe
  "Says how a collection starts.
  - values: a collection, a text or nil"
  [values]
  (if-let [[head & others] (seq values)]
    (str "starts with " head ", then " (count others) " more")
    "empty"))

(defn pairs
  "Each item with the one after it.
  - values: any collection in order"
  [values]
  (map vector values (rest values)))

(defn rising?
  "Says if each number is bigger than the one before.
  - numbers: any collection of numbers"
  [numbers]
  (every? (fn [[one following]] (< one following))
          (pairs numbers)))

(defn -main
  "Shows the same functions on different collections."
  []
  (println (map second-item [[1 2 3] "abc" {:a 1, :b 2} nil]))
  (println (map describe [[1 2 3] "" nil]))
  (println (pairs [1 2 3 4]))
  (println (map rising? [[1 2 3] [1 3 2]])))
