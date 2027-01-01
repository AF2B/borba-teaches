(ns episode30
  "Reads orders, refuses the bad lines and adds the totals."
  (:require
   [clojure.java.io :as io]
   [clojure.string :as str]))

(defn- refusal [number reason]
  {:error {:line number, :reason reason}})

(defn parse-order
  "Reads one line of the file.
  - number: the place of the line, from one on
  - line: a customer and an amount in cents, with a comma between them
  Returns {:ok order}, or {:error ...} with the line and the reason."
  [number line]
  (let [fields           (map str/trim (str/split line #"," -1))
        [customer cents] fields
        amount           (some-> cents parse-long)]
    (cond
      (not= 2 (count fields))             (refusal number :wrong-shape)
      (str/blank? customer)               (refusal number :no-customer)
      (or (nil? amount) (neg? amount))    (refusal number :bad-amount)
      :else                               {:ok {:customer customer
                                                :cents    amount}})))

(defn parse-all
  "Reads every line. No line disappears: it is an order or a refusal.
  - lines: texts"
  [lines]
  (let [results (map parse-order (iterate inc 1) lines)]
    {:orders   (keep :ok results)
     :refusals (keep :error results)}))

(defn totals
  "How much each customer ordered.
  - orders: maps with :customer and :cents"
  [orders]
  (reduce (fn [result {:keys [customer cents]}]
            (update result customer (fnil + 0) cents))
          (sorted-map)
          orders))

(defn explain
  "Describes a refusal for a person.
  - refusal: a map with :line and :reason"
  [{:keys [line reason]}]
  (str "line " line ": "
       (case reason
         :wrong-shape "expected a name and an amount"
         :no-customer "the name is missing"
         :bad-amount  "the amount is not valid")))

(defn report
  "The lines that the program prints.
  - lines: the lines of the file"
  [lines]
  (let [{:keys [orders refusals]} (parse-all lines)]
    (concat
     (for [[customer cents] (totals orders)]
       (str customer ": " cents))
     [(str "total: " (reduce + 0 (map :cents orders)))]
     (map explain refusals))))

(defn conserves-money?
  "Says if the totals have all the money of the orders, no more and no less.
  - orders: maps with :customer and :cents"
  [orders]
  (= (reduce + 0 (map :cents orders))
     (reduce + 0 (vals (totals orders)))))

(def small-cases
  "Every list of up to three orders with two customers and three amounts."
  (let [one-order (for [customer ["ana" "bia"]
                        cents    [0 1 250]]
                    {:customer customer, :cents cents})
        longer    (fn [lists]
                    (for [orders lists, order one-order]
                      (conj orders order)))]
    (into [] cat (take 4 (iterate longer [[]])))))

(defn -main
  "Prints the report of the orders file."
  []
  (with-open [reader (io/reader (io/resource "orders.csv"))]
    (run! println (report (line-seq reader)))))
