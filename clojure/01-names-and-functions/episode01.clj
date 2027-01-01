(ns episode01
  "Names and functions.")

(def price
  "The price of one coffee."
  10)

(def total
  "The price with shipping."
  (+ price 2))

(defn twice
  "Returns two times a number.
  - number: any number"
  [number]
  (* number 2))

(defn with-shipping
  "Adds the shipping to a value.
  - value: the price of the items"
  [value]
  (+ value 2))

(defn receipt
  "Describes the current price."
  []
  (str "price: " price))

(defn area
  "The area of a rectangle.
  - width: one side
  - height: the other side"
  [width height]
  (let [result (* width height)]
    result))

(defn greet
  "Greets a person.
  - person: the name, or nothing to greet everyone"
  ([] (greet "everyone"))
  ([person] (str "Hello, " person "!")))

(defn sum-all
  "Adds any amount of numbers.
  - numbers: the numbers to add"
  [& numbers]
  (apply + numbers))

(def add-three
  "Adds three to a number."
  (partial + 3))

(def twice-with-shipping
  "Doubles a value, then adds the shipping."
  (comp with-shipping twice))

(defn -main
  "Shows each function at work."
  []
  (println "total:" total)
  (println "twice 5:" (twice 5))
  (println "area:" (area 3 4))
  (println (greet))
  (println (greet "Ana"))
  (println "sum-all:" (sum-all 1 2 3 4))
  (println "twice-with-shipping 10:" (twice-with-shipping 10)))
