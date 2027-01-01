(ns episode26
  "Using what the JVM already has."
  (:import
   (java.time DayOfWeek LocalDate YearMonth)
   (java.time.temporal ChronoUnit)
   (java.util ArrayList)))

(set! *warn-on-reflection* true)

(defn shout
  "Writes a text in capital letters.
  - text: any text"
  [^String text]
  (str (.toUpperCase text) "!"))

(defn days-between
  "How many days there are from one date to another.
  - start: a LocalDate
  - end: a LocalDate"
  [start end]
  (.between ChronoUnit/DAYS start end))

(defn next-workday
  "The next day that is not in a weekend.
  - date: a LocalDate"
  [^LocalDate date]
  (->> (iterate #(.plusDays ^LocalDate % 1) (.plusDays date 1))
       (remove #(#{DayOfWeek/SATURDAY DayOfWeek/SUNDAY}
                 (.getDayOfWeek ^LocalDate %)))
       first))

(defn last-day
  "The last day of a month.
  - year: such as 2028
  - month: from 1 to 12"
  [year month]
  (.atEndOfMonth (YearMonth/of (int year) (int month))))

(defn java-list
  "Builds a Java list for a library that asks for one.
  - values: any collection"
  [values]
  (let [result (ArrayList.)]
    (run! #(.add result %) values)
    result))

(defn -main
  "Shows dates and texts of Java."
  []
  (println (shout "sale"))
  (println (days-between (LocalDate/of 2026 12 25) (LocalDate/of 2027 1 1)))
  (println (str (next-workday (LocalDate/of 2027 1 1))))
  (println (str (last-day 2028 2)))
  (println (str (java-list [1 2 3]))))
