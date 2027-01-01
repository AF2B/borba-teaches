(ns shop.price
  "Prices in cents, and their form as text.")

(def ^:private cents-per-unit 100)

(def ^:private price-form
  "Up to twelve digits, a point and two digits."
  #"(\d{1,12})\.(\d{2})")

(defn parse
  "Reads a price such as 12.50.
  - text: what someone typed
  Returns the cents, or nil for any other form."
  [text]
  (when-let [[_ units cents] (re-matches price-form text)]
    (+ (* cents-per-unit (parse-long units))
       (parse-long cents))))

(defn render
  "Writes a price in the form that `parse` reads.
  - cents: a whole number, zero or more"
  [cents]
  (format "%d.%02d"
          (quot cents cents-per-unit)
          (rem cents cents-per-unit)))
