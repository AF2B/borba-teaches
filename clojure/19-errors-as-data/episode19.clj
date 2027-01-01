(ns episode19
  "Failures with a reason."
  (:require
   [clojure.string :as str]))

(defn check-name
  "Accepts a name that is not blank.
  - line: a map with :name
  Returns {:ok line}, or {:error ...} with :order/blank-name."
  [{product :name :as line}]
  (if (str/blank? product)
    {:error {:type :order/blank-name}}
    {:ok line}))

(defn check-amount
  "Turns the amount into a number.
  - line: a map with :amount as text
  Returns {:ok line}, or {:error ...} with :order/bad-amount."
  [{:keys [amount] :as line}]
  (if-let [number (parse-long amount)]
    {:ok (assoc line :amount number)}
    {:error {:type :order/bad-amount, :text amount}}))

(defn then
  "Runs the next step only when the previous one went well.
  - result: {:ok value} or {:error reason}
  - step: a function from value to result"
  [{:keys [ok error] :as result} step]
  (if error result (step ok)))

(defn parse-line
  "Checks a whole line and stops at the first problem.
  - line: a map with :name and :amount"
  [line]
  (-> {:ok line}
      (then check-name)
      (then check-amount)))

(defn all-problems
  "Every problem of a line, not only the first.
  - line: a map with :name and :amount"
  [line]
  (keep (comp :type :error) [(check-name line) (check-amount line)]))

(defn explain
  "Describes a problem for a person.
  - error: a map with :type"
  [{:keys [text] :as error}]
  (case (:type error)
    :order/blank-name "the name is missing"
    :order/bad-amount (str "'" text "' is not an amount")))

(defn read-settings
  "Reads a file of settings. The file is outside the program, so it may fail.
  - path: where the file is"
  [path]
  (try
    {:ok (slurp path)}
    (catch java.io.FileNotFoundException _
      {:error {:type :settings/not-found, :path path}})))

(defn withdraw
  "Takes money out of a balance. Callers must check the balance before.
  - balance: in cents
  - cents: how much to take"
  [balance cents]
  (when (< balance cents)
    (throw (ex-info "balance is too low" {:balance balance, :cents cents})))
  (- balance cents))

(defn -main
  "Shows results with and without problems."
  []
  (println (parse-line {:name "tea", :amount "2"}))
  (println (parse-line {:name "tea", :amount "two"}))
  (println (all-problems {:name "", :amount "two"}))
  (println (explain (:error (parse-line {:name "", :amount "2"}))))
  (println (read-settings "missing.edn")))
