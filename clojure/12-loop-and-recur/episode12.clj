(ns episode12
  "Repeating without loops that change variables.")

(defn total
  "Adds the numbers with plain recursion.
  - numbers: a collection of numbers"
  [numbers]
  (if (empty? numbers)
    0
    (+ (first numbers) (total (rest numbers)))))

(defn fast-total
  "Adds the numbers without growing the stack.
  - numbers: a collection of numbers"
  [numbers]
  (loop [left    numbers
         so-far 0]
    (if (empty? left)
      so-far
      (recur (rest left) (+ so-far (first left))))))

(defn countdown
  "The numbers from one down to zero.
  - start: a whole number, zero or more"
  [start]
  (if (zero? start)
    [0]
    (cons start (countdown (dec start)))))

(defn digits
  "How many digits a number has.
  - number: a whole number, zero or more"
  [number]
  (loop [left   number
         amount 1]
    (if (< left 10)
      amount
      (recur (quot left 10) (inc amount)))))

(defn -main
  "Shows both kinds of recursion."
  []
  (println (total [5 3 2]) (fast-total [5 3 2]))
  (println (fast-total (range 1000000)))
  (println (countdown 3))
  (println (digits 2026)))
