(ns episode16
  "Connecting steps."
  (:require
   [clojure.string :as str]))

(defn long-words
  "How many words have more than four letters.
  - text: any text"
  [text]
  (->> (str/split text #"\s+")
       (filter #(< 4 (count %)))
       count))

(defn long-words-inside-out
  "The same as long-words, without the arrow.
  - text: any text"
  [text]
  (count (filter #(< 4 (count %)) (str/split text #"\s+"))))

(defn ship
  "Marks an order as shipped.
  - order: a map with :total"
  [order]
  (-> order
      (assoc :status :shipped)
      (update :total + 1500)
      (dissoc :draft?)))

(defn close-order
  "Applies only the changes that fit.
  - order: a map with :total, :gift? and :coupon"
  [{:keys [gift? coupon] :as order}]
  (cond-> order
    gift?  (assoc :wrapping :paper)
    coupon (update :total - coupon)))

(def clean
  "Trims a text and makes it lower case."
  (comp str/lower-case str/trim))

(def small-even-triples
  "A recipe of steps that does not know where the numbers come from."
  (comp (map #(* 3 %))
        (filter even?)
        (take 3)))

(defn -main
  "Shows each way to connect steps."
  []
  (println (long-words "strong black coffee now"))
  (println (ship {:total 1000, :draft? true}))
  (println (close-order {:total 1000, :coupon 200}))
  (println (pr-str (clean "  Hello ")))
  (println (into [] small-even-triples (range))))
