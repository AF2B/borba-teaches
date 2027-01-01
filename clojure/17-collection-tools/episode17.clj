(ns episode17
  "Tools that answer common questions about collections.")

(def sales
  "Sales with a city and a price in cents."
  [{:city "Recife", :cents 1250}
   {:city "Natal", :cents 300}
   {:city "Recife", :cents 990}
   {:city "Belém", :cents 700}])

(defn total-by-city
  "The sum of each city.
  - all-sales: maps with :city and :cents"
  [all-sales]
  (-> (group-by :city all-sales)
      (update-vals #(reduce + (map :cents %)))))

(defn ranking
  "Cities from the biggest total to the smallest.
  - all-sales: maps with :city and :cents"
  [all-sales]
  (sort-by val > (total-by-city all-sales)))

(defn menu
  "Every size with every drink, except one that does not exist.
  - sizes: keywords
  - drinks: keywords"
  [sizes drinks]
  (for [size  sizes
        drink drinks
        :when (not= [:large :espresso] [size drink])]
    [size drink]))

(defn numbered
  "Writes each item with its place, from one on.
  - items: texts"
  [items]
  (map-indexed (fn [index item] (str (inc index) ". " item)) items))

(defn -main
  "Shows each tool."
  []
  (println (total-by-city sales))
  (println (ranking sales))
  (println (menu [:small :large] [:espresso :latte]))
  (println (numbered ["tea" "coffee"])))
