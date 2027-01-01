(ns series.snippet
  "Pieces of the source file of an episode, so that a page never shows code that
  was not compiled."
  (:require
   [clojure.string :as str]))

(def ^:private keywords
  "What may come before the name of a declaration."
  ["" "(def " "(def ^:private " "(def ^:dynamic " "(defn " "(defn- "
   "(defmacro " "(defmulti " "(defprotocol " "(defrecord " "(deftest "
   "(defspec " "(s/def " "def " "partial def " "theorem " "structure " "inductive "
   "class " "abbrev " "instance " "@[simp] theorem "])

(defn- starts-with-word? [line prefix]
  (and (str/starts-with? line prefix)
       (or (= (count line) (count prefix))
           (contains? #{\space \, \.} (nth line (count prefix))))))

(defn- without-comment [lines]
  (let [[line & others :as filled] (drop-while str/blank? lines)]
    (cond
      (nil? line)
      []

      (str/starts-with? line "/-")
      (rest (drop-while #(not (str/ends-with? % "-/")) filled))

      (str/starts-with? line ";")
      (drop-while #(str/starts-with? % ";") others)

      :else filled)))

(defn- without-docstring
  "In Clojure the documentation is a string on the line after the name. It ends
  the line, because the parameters or the value come next."
  [[line following & others :as lines]]
  (if (and following
           (str/starts-with? line "(def")
           (str/starts-with? (str/triml following) "\""))
    (let [text  (cons (subs (str/triml following) 1) others)
          after (drop-while #(not (str/ends-with? % "\"")) text)]
      (if (seq after)
        (cons line (rest after))
        lines))
    lines))

(defn find-declaration
  "Finds a declaration by its name and leaves its comment and its docstring out. A
  declaration ends at the first blank line.
  - source: the whole source file
  - wanted: the name, or the start of the line that defines it
  Returns the text, or nil when there is no such declaration."
  [source wanted]
  (let [defines? (fn [line]
                   (some #(starts-with-word? line (str % wanted)) keywords))]
    (->> (str/split source #"\n\n")
         (map (comp without-comment str/split-lines))
         (filter (partial some defines?))
         first
         without-docstring
         (str/join "\n")
         not-empty)))
