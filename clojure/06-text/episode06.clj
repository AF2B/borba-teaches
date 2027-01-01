(ns episode06
  "Working with text."
  (:require
   [clojure.string :as str]))

(defn slug
  "Turns a title into part of an address.
  - title: any text"
  [title]
  (-> title
      str/trim
      str/lower-case
      (str/replace #"\s+" "-")))

(defn price-label
  "Writes cents as a price.
  - cents: a whole number, zero or more"
  [cents]
  (format "%d.%02d" (quot cents 100) (rem cents 100)))

(defn csv-line
  "Joins the fields of a line with commas.
  - fields: any values"
  [fields]
  (str/join "," fields))

(defn order-code?
  "Says if a text is an order code: two capital letters and four digits.
  - text: what someone typed"
  [text]
  (some? (re-matches #"[A-Z]{2}\d{4}" text)))

(defn -main
  "Shows the text functions."
  []
  (println (slug "  Strong Black Coffee "))
  (println (price-label 1205))
  (println (csv-line ["ana" 1250 :paid]))
  (println (map order-code? ["AB1234" "ab12"])))
