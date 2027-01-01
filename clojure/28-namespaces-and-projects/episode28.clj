(ns episode28
  "Using the code of another file."
  (:require
   [shop.price :as price]))

(defn total
  "Adds prices written as text. Texts that are not prices are left out.
  - texts: a collection of texts"
  [texts]
  (->> texts
       (keep price/parse)
       (reduce + 0)
       price/render))

(defn -main
  "Adds some prices."
  []
  (println "total:" (total ["12.50" "3.05" "free"])))
