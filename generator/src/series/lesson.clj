(ns series.lesson
  "The text of an episode: a small subset of Markdown with blocks for drawings
  and for code that runs.

  A part that cannot be read becomes a map with :problem."
  (:require
   [clojure.string :as str]
   [series.scene :as scene]))

(defn- problem [& parts]
  {:problem (apply str parts)})

(defn- fields [line]
  (mapv str/trim (str/split line #" \| " -1)))

(defn- command
  "A command to run. Its line in the lesson tells it apart from an equal one."
  [line text]
  (if (str/starts-with? text "!")
    {:line line, :input (subs text 1), :must-fail? true}
    {:line line, :input text, :must-fail? false}))

(defn dedent
  "Takes out the spaces that only say that a line continues the one above.
  - text: a command of one or more lines"
  [text]
  (let [[line & others] (str/split-lines text)
        filled          (remove str/blank? others)
        margin          (if (seq filled)
                          (apply min (map #(count (re-find #"^ *" %)) filled))
                          0)]
    (str/join "\n" (cons line (map #(subs % (min margin (count %))) others)))))

(defn- commands
  "A line that starts with a space or a bar continues the command above it."
  [lines]
  (when-let [[[line text] & others] (seq (drop-while (comp str/blank? second)
                                                     lines))]
    (let [continues?   (fn [[_ following]] (re-find #"^[ |]" following))
          [more after] (split-with continues? others)]
      (cons (command line (str/join "\n" (cons text (map second more))))
            (lazy-seq (commands after))))))

(defn- reading [[_ text]]
  (let [[code meaning :as row] (fields text)]
    (if (= 2 (count row))
      {:code code, :meaning meaning}
      (problem "expected 'code | meaning': " text))))

(defn- way
  "A row of the table of forms. In the example, ⏎ starts another line."
  [[line text]]
  (let [[title usage declaration example :as row] (fields text)]
    (if (<= 2 (count row) 4)
      (cond-> {:name title, :usage usage}
        (not (contains? #{nil "-"} declaration)) (assoc :declaration declaration)
        example (assoc :example
                       (command line (str/replace example " ⏎ " "\n "))))
      (problem "expected 'name | use | declaration | example': " text))))

(defn- special-block [header body]
  (let [[kind argument] (str/split (str/trim header) #"\s+" 2)
        filled          (remove (comp str/blank? second) body)]
    (case kind
      "scene" {:type  :drawing
               :scene (scene/parse (or argument "") (map second body))}
      "code"  {:type :code, :names (mapv str/trim (str/split argument #";"))}
      "file"  {:type :file, :path argument}
      "run"   {:type :run, :commands (vec (commands body))}
      "read"  {:type :reading, :rows (mapv reading filled)}
      "ways"  {:type :ways, :rows (mapv way filled)}
      (problem "unknown block: " header))))

(defn- text-block [line]
  (condp #(str/starts-with? %2 %1) line
    "## "  {:type :heading, :text (subs line 3)}
    "### " {:type :subheading, :text (subs line 4)}
    {:type :paragraph, :text line}))

(defn- split-at-line
  "Splits at the first line equal to `mark` and leaves it out."
  [mark lines]
  (let [[before after] (split-with (fn [[_ text]] (not= mark text)) lines)]
    [before (rest after) (some? (seq after))]))

(defn- blocks [lines]
  (when-let [[[_ text] & others] (seq (drop-while (comp str/blank? second)
                                                  lines))]
    (cond
      (= "<<<" text)
      (let [[left after-left]   (split-at-line "---" others)
            [right after-right] (split-at-line ">>>" after-left)]
        (cons {:type  :columns
               :left  (vec (blocks left))
               :right (vec (blocks right))}
              (lazy-seq (blocks after-right))))

      (str/starts-with? text ":::")
      (let [header             (subs text 3)
            [body after ends?] (split-at-line ":::" others)]
        (if ends?
          (cons (special-block header body) (lazy-seq (blocks after)))
          [(problem "block without an end: " header)]))

      :else (cons (text-block text) (lazy-seq (blocks others))))))

(defn parse
  "Reads the text of an episode.
  - text: the content of lesson.txt
  Returns a map with :title, :topic, :lede and :blocks."
  [text]
  (let [lines                         (str/split-lines text)
        [_ title topic lede & others] (re-find
                                       #"^# (.+)\ntopic: (.+)\n> (.+)" text)]
    (if (and title topic lede)
      {:title  title
       :topic  topic
       :lede   lede
       :blocks (vec (blocks (drop 3 (map-indexed vector lines))))}
      (problem "an episode starts with '# title', 'topic: ...' and '> summary'"
               (str/join others)))))

(defn- parts
  "Every map inside a lesson, in reading order."
  [lesson]
  (filter map? (tree-seq coll? seq lesson)))

(defn all-commands
  "Every command of a lesson, in reading order.
  - lesson: what `parse` returns"
  [lesson]
  (sort-by :line (filter :input (parts lesson))))

(defn problems
  "Every mistake of a lesson: what could not be read, and drawings that would
  confuse the reader.
  - lesson: what `parse` returns
  Returns a seq of sentences."
  [lesson]
  (if-let [unread (seq (keep :problem (parts lesson)))]
    unread
    (mapcat scene/problems (keep :scene (parts lesson)))))
