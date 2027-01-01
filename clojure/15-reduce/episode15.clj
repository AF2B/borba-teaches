(ns episode15
  "Many values into one.")

(def sales
  "Sales with a product and a price in cents."
  [{:product :coffee, :cents 1250}
   {:product :bread, :cents 300}
   {:product :coffee, :cents 990}])

(defn highest
  "The biggest number.
  - numbers: at least one number"
  [numbers]
  (reduce max numbers))

(defn total-by-product
  "How much each product sold.
  - all-sales: maps with :product and :cents"
  [all-sales]
  (reduce (fn [totals {:keys [product cents]}]
            (update totals product (fnil + 0) cents))
          {}
          all-sales))

(defn sum-and-count
  "The sum and the amount, in one pass.
  - numbers: any collection of numbers"
  [numbers]
  (reduce (fn [result number]
            (-> result
                (update :sum + number)
                (update :amount inc)))
          {:sum 0, :amount 0}
          numbers))

(defn first-negative
  "The first number below zero, or nil.
  - numbers: any collection of numbers, even an endless one"
  [numbers]
  (reduce (fn [_ number]
            (when (neg? number) (reduced number)))
          nil
          numbers))

(defn -main
  "Shows each reduction."
  []
  (println (highest [3 9 4]))
  (println (total-by-product sales))
  (println (sum-and-count [10 20 30]))
  (println (first-negative [4 -2 7 -9])))
