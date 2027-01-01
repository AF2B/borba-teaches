(ns episode14
  "Values made only when someone asks.")

(def powers
  "Every power of two, without an end."
  (iterate #(* 2 %) 1))

(defn first-above
  "The first power of two bigger than a limit.
  - limit: any number"
  [limit]
  (first (drop-while #(<= % limit) powers)))

(defn noisy-inc
  "Adds one and prints, to show when it runs.
  - number: any number"
  [number]
  (print (str "[" number "] "))
  (inc number))

(defn fibonacci
  "The Fibonacci numbers from two neighbours on.
  - one: a number of the series
  - following: the next number"
  [one following]
  (lazy-seq
   (cons one (fibonacci following (+ one following)))))

(defn -main
  "Shows pieces of endless sequences."
  []
  (println (take 8 powers))
  (println (first-above 1000))
  (println (take 10 (fibonacci 0 1))))
