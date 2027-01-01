(ns episode21
  "One name, one body for each kind of data.")

(defmulti describe
  "Describes a payment.
  - payment: a map with :kind"
  :kind)

(defmethod describe :cash [_]
  "paid in cash")

(defmethod describe :card [{:keys [brand installments]}]
  (str brand " in " installments "x"))

(defmethod describe :transfer [{:keys [bank]}]
  (str "transfer from " bank))

(defmulti shipping
  "The shipping price in cents.
  - order: a map with :region and :cents"
  (fn [{:keys [region cents]}]
    [region (if (< cents 10000) :small :big)]))

(defmethod shipping [:local :small] [_] 500)

(defmethod shipping [:local :big] [_] 0)

(defmethod shipping :default [{:keys [region] :as order}]
  (throw (ex-info "no shipping rule" {:region region, :order order})))

(def payment-kinds
  "Every kind of payment that the program must describe."
  #{:cash :card :transfer})

(defn kinds-without-description
  "Kinds of payment that nobody described yet. It must be empty."
  []
  (remove (methods describe) payment-kinds))

(defn -main
  "Describes one payment of each kind."
  []
  (run! (comp println describe)
        [{:kind :cash}
         {:kind :card, :brand "Visa", :installments 3}
         {:kind :transfer, :bank "Acme Bank"}])
  (println (shipping {:region :local, :cents 2500}))
  (println "missing:" (kinds-without-description)))
