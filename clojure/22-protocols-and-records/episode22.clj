(ns episode22
  "Contracts that many types can follow.")

(defprotocol Display
  "Values that a customer can read."
  (display [value] "The text for a customer.")
  (width [value] "How many columns the text needs."))

(defrecord Money [cents]
  Display
  (display [_]
    (format "%d.%02d" (quot cents 100) (rem cents 100)))
  (width [value]
    (count (display value))))

(extend-protocol Display
  String
  (display [value] value)
  (width [value] (count value))

  nil
  (display [_] "-")
  (width [_] 1))

(defn cell
  "Writes a value with spaces until it fills a column.
  - size: how many columns
  - value: anything that follows Display"
  [size value]
  (str (display value)
       (apply str (repeat (- size (width value)) " "))))

(defn loud
  "A Display that wraps another one.
  - inner: anything that follows Display"
  [inner]
  (reify Display
    (display [_] (str (display inner) "!"))
    (width [_] (inc (width inner)))))

(defn -main
  "Shows three types behind one contract."
  []
  (println (map display [(->Money 1250) "coffee" nil]))
  (println (str "[" (cell 8 (->Money 1250)) "]"))
  (println (display (loud "sale")))
  (println (:cents (->Money 1250))))
