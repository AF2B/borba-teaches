(ns episode27
  "Code that writes code.")

(defmacro unless
  "Runs the body only when the test fails.
  - condition: what to ask
  - body: what to run"
  [condition & body]
  `(if ~condition nil (do ~@body)))

(defmacro timed
  "Runs an expression and returns its value with a label.
  - label: a text
  - expression: what to run"
  [label expression]
  `(let [value# ~expression]
     {:label ~label
      :code  '~expression
      :value value#}))

(defn unless-function
  "The same idea as a function. It does not work: the value arrives calculated.
  - condition: any value
  - value: any value"
  [condition value]
  (if condition nil value))

(defn simplify
  "Takes useless sums with zero out of an expression.
  - expression: code as data"
  [expression]
  (if (and (seq? expression) (= '+ (first expression)))
    (let [parts (remove #(= 0 %) (map simplify (rest expression)))]
      (if (= 1 (count parts))
        (first parts)
        (cons '+ parts)))
    expression))

(defn -main
  "Shows code handled as data."
  []
  (println (unless false :ran))
  (println (timed "sum" (+ 1 2)))
  (println (simplify '(+ 0 (+ 3 0) 4))))
