(ns episode25
  "Talking to the world outside."
  (:require
   [clojure.edn :as edn]
   [clojure.java.io :as io]
   [clojure.string :as str]))

(defn parse-order
  "Turns one line into an order.
  - line: a name and an amount with a comma between them"
  [line]
  (let [[customer cents] (map str/trim (str/split line #","))]
    {:customer customer, :cents (parse-long cents)}))

(defn total
  "Adds the amounts of the orders.
  - lines: the lines of the file"
  [lines]
  (transduce (map (comp :cents parse-order)) + 0 lines))

(defn total-of-file
  "The total of a file, one line at a time.
  - path: anything that io/reader opens"
  [path]
  (with-open [reader (io/reader path)]
    (total (line-seq reader))))

(defn lines-too-late
  "A mistake on purpose: the file closes before anyone reads it.
  - path: anything that io/reader opens"
  [path]
  (with-open [reader (io/reader path)]
    (map str/upper-case (line-seq reader))))

(defn save!
  "Writes data so that the program can read it again.
  - path: where to write
  - data: any plain data"
  [path data]
  (spit path (pr-str data)))

(defn load-data
  "Reads data written by save!.
  - path: where the file is"
  [path]
  (edn/read-string (slurp path)))

(defn -main
  "Reads the orders and prints the total."
  []
  (println "total:" (total-of-file (io/resource "orders.txt"))))
