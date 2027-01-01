(ns episode11
  "Functions that receive and return functions.")

(def prices
  "Prices in cents."
  [1250 300 990])

(defn at-most
  "Makes a function that says if a price fits a limit.
  - limit: in cents"
  [limit]
  (fn [price]
    (<= price limit)))

(defn apply-twice
  "Applies a function two times.
  - change: a function of one value
  - value: where it starts"
  [change value]
  (change (change value)))

(defn transform
  "Like map, written by hand.
  - change: a function of one value
  - values: any collection"
  [change values]
  (if (empty? values)
    []
    (cons (change (first values))
          (transform change (rest values)))))

(defn keep-only
  "Like filter, written by hand.
  - wanted?: a function that answers yes or no
  - values: any collection"
  [wanted? values]
  (cond
    (empty? values)          []
    (wanted? (first values)) (cons (first values)
                                   (keep-only wanted? (rest values)))
    :else                    (keep-only wanted? (rest values))))

(defn -main
  "Shows functions used as values."
  []
  (println (map #(* 2 %) prices))
  (println (filter (at-most 1000) prices))
  (println (apply-twice inc 10))
  (println (transform inc [1 2 3]) (keep-only odd? [1 2 3])))
