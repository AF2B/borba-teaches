(ns episode24
  "Doing things at the same time.")

(set! *warn-on-reflection* true)

(defn slow-price
  "Pretends to ask another service for a price.
  - product: a keyword"
  [product]
  (Thread/sleep 100)
  ({:coffee 1250, :bread 300, :tea 700} product))

(defn total-in-parallel
  "Asks for every price at the same time and adds them.
  - products: keywords"
  [products]
  (let [asked (mapv #(future (slow-price %)) products)]
    (reduce + (map deref asked))))

(defn price-or-timeout
  "Waits for a price, but not forever.
  - product: a keyword
  - limit: in milliseconds"
  [product limit]
  (deref (future (slow-price product)) limit :timeout))

(defn transfer!
  "Moves money between two accounts, or changes nothing.
  - from: a ref with a balance
  - to: another one
  - cents: how much to move"
  [from to cents]
  (dosync
   (when (< @from cents)
     (throw (ex-info "balance is too low" {:balance @from})))
   (alter from - cents)
   (alter to + cents)))

(defn busy-transfers
  "Many transfers in both directions at once. Returns the sum of the balances.
  - times: how many transfers in each direction"
  [times]
  (let [one     (ref 1000000)
        other   (ref 1000000)
        forward (future (dotimes [_ times] (transfer! one other 10)))
        back    (future (dotimes [_ times] (transfer! other one 5)))]
    @forward
    @back
    (+ @one @other)))

(defn -main
  "Shows futures, limits and transactions."
  []
  (println (total-in-parallel [:coffee :bread :tea]))
  (println (price-or-timeout :coffee 10))
  (println (busy-transfers 10000))
  (shutdown-agents))
