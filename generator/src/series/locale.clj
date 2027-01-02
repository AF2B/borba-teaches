(ns series.locale
  "The human languages of the site. English is the original. A translation has
  the same lines in the same places, so both share the code that runs."
  (:require
   [series.lesson :as lesson]))

(set! *warn-on-reflection* true)

(def ^:private places
  "Where each human language lives. Every one is defined here, once."
  {:en    {:lesson-file "lesson.txt", :folder ""}
   :pt-BR {:lesson-file "lesson.pt-BR.txt", :folder "pt-BR/"}})

(def locales
  "Every human language, the original first."
  [:en :pt-BR])

(defn lesson-file
  "The name of the file that holds the lesson in a human language.
  - locale: a member of `locales`"
  [locale]
  (:lesson-file (places locale)))

(defn folder
  "Where the site of a human language is, below the main address.
  - locale: a member of `locales`"
  [locale]
  (:folder (places locale)))

(defn original
  "The lesson that the others translate.
  - lessons: the lessons of an episode, by locale"
  [lessons]
  (lessons (first locales)))

(defn- skeleton
  "What a translation must keep: the kind of each block, the code it shows, and
  how many parts it has."
  [{:keys [rows scene left right] :as block}]
  {:block        (select-keys block [:type :names :path])
   :declarations (map :declaration rows)
   :steps        (count (:steps scene))
   :shapes       (map :name (:shapes scene))
   :columns      (map #(map skeleton %) [left right])})

(defn differences
  "Every place where a translation left the original.
  - source, translation: what `lesson/parse` returns
  Returns a seq of sentences, empty when they match."
  [source translation]
  (let [commands  (map lesson/all-commands [source translation])
        skeletons (map #(map skeleton (:blocks %)) [source translation])]
    (concat
     (when (apply not= (map count commands))
       ["a translation must run as many commands as the original"])
     (for [[one other] (apply map vector commands)
           :when       (not= one other)]
       (str "line " (:line other) ": expected the command " (:input one)))
     (when (apply not= (map count skeletons))
       ["a translation must have as many blocks as the original"])
     (for [[position one other] (apply map vector (range) skeletons)
           :when                (not= one other)]
       (str "block " (inc position) " does not match the original")))))
