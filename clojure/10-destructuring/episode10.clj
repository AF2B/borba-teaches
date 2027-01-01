(ns episode10
  "Taking values apart.")

(def order
  "An order with nested data."
  {:id      7
   :total   2500
   :address {:city "Recife"
             :zip  "50000"}
   :items   [["coffee" 2] ["bread" 1]]})

(defn distance
  "The distance between two points, walking along streets.
  - from: a vector with two numbers
  - to: another one"
  [[from-x from-y] [to-x to-y]]
  (+ (abs (- to-x from-x))
     (abs (- to-y from-y))))

(defn summary
  "Describes an order.
  - order: a map with :id and :total"
  [{:keys [id total]}]
  (str "#" id ": " total))

(defn shipping-label
  "Where to send an order.
  - order: a map with :address and maybe :notes"
  [{:keys           [id notes]
    {:keys [city]}  :address
    :or             {notes "no notes"}}]
  (str id " -> " city " (" notes ")"))

(defn first-and-others
  "Splits a collection.
  - values: any collection in order"
  [[head & others]]
  {:head head, :others others})

(defn resize
  "Describes a resize with options.
  - photo: the name of the file
  - options: :width and :quality, both optional"
  [photo & {:keys [width quality], :or {width 800, quality 90}}]
  (str photo " " width "px " quality "%"))

(defn -main
  "Shows each way to take a value apart."
  []
  (println (distance [0 0] [3 4]))
  (println (summary order))
  (println (shipping-label order))
  (println (first-and-others [1 2 3]))
  (println (resize "cat.png" :width 200)))
