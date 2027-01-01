(ns series.scene
  "Animated drawings: their text form, and the checks that keep them readable.

  A scene has shapes and steps. Each step has two phases: first the plain
  actions, then the ones marked with a dot. A line that cannot be read becomes a
  map with :problem, so that one build reports every mistake."
  (:require
   [clojure.string :as str]))

(def scene-width
  "Every drawing has the same width, so text has the same size in all of them."
  480)

(def tones
  "The meanings that a colour carries."
  #{:white :dark :blue :red :ghost :green})

(def ^:private default-tone
  "The colour of each kind of element when the text names none."
  {:cube  :white
   :tag   :white
   :label :white
   :frame :ghost
   :pipe  :white
   :arrow :white})

(defn- problem [& parts]
  {:problem (apply str parts)})

;; Reading -------------------------------------------------------------------

(defn- word-and-rest [text]
  (let [[word others] (str/split (str/trim text) #"\s+" 2)]
    [word (or others "")]))

(defn- numbers-and-rest
  "Reads `amount` whole numbers from the start of a text. Returns nil when there
  are fewer."
  [amount text]
  (let [pattern (re-pattern (str "^\\s*"
                                 (str/join "\\s+" (repeat amount "(-?\\d+)"))
                                 "(.*)$"))]
    (when-let [groups (re-find pattern text)]
      [(mapv parse-long (subvec groups 1 (inc amount)))
       (str/trim (peek groups))])))

(defn- split-tone
  "Separates a colour written at the end, such as :blue. A misspelled colour is a
  mistake, because the reader would see it as text."
  [text]
  (if-let [[_ before word] (re-find #"^(|.*\s):([a-z]+)$" text)]
    (let [tone (keyword word)]
      (if (tones tone)
        {:text (str/trim before)
         :tone tone}
        (problem "unknown colour: " word)))
    {:text text}))

(defn- path [text]
  (let [corners (mapv #(re-matches #"(-?\d+),(-?\d+)" %)
                      (str/split text #"\s+"))]
    (if (every? some? corners)
      (mapv (fn [[_ x y]] [(parse-long x) (parse-long y)]) corners)
      (problem "expected x,y in: " text))))

(defn- placed-form [kind text]
  (if-let [[point content] (numbers-and-rest 2 text)]
    {:kind  kind
     :point point
     :text  content}
    (problem "expected a place in: " text)))

(defn- cube-form [text]
  (let [form          (placed-form :cube text)
        [plate label] (str/split (:text form "") #"\|" 2)]
    (cond-> (assoc form :text (str/trim plate))
      (not (str/blank? label)) (assoc :label (str/trim label)))))

(defn- frame-form [text]
  (if-let [[[x y width height] title] (numbers-and-rest 4 text)]
    {:kind   :frame
     :point  [x y]
     :width  width
     :height height
     :text   title}
    (problem "expected a place and a size in: " text)))

(defn- shape-form [kind text]
  (case kind
    "cube"  (cube-form text)
    "tag"   (placed-form :tag text)
    "text"  (placed-form :label text)
    "frame" (frame-form text)
    "pipe"  {:kind :pipe, :points (path text)}
    "arrow" {:kind :arrow, :points (path text)}
    (problem "unknown element: " kind)))

(defn- parse-shape [line]
  (let [[kind after-kind]    (word-and-rest line)
        [marked arguments]   (word-and-rest after-kind)
        {:keys [text tone] :as content} (split-tone arguments)]
    (if (:problem content)
      content
      (let [form (shape-form kind text)]
        (assoc form
               :name (str/replace-first marked #"^-" "")
               :visible? (not (str/starts-with? marked "-"))
               :tone (or tone (default-tone (:kind form))))))))

(defn- write-actions [target argument]
  (let [{:keys [text tone] :as content} (split-tone argument)]
    (cond
      (:problem content) [content]
      tone               [{:target target, :change :write, :text text}
                          {:target target, :change :paint, :tone tone}]
      :else              [{:target target, :change :write, :text text}])))

(defn- move-action [target argument]
  (if-let [[point] (numbers-and-rest 2 argument)]
    {:target target, :change :move, :point point}
    (problem "expected a place in: " argument)))

(defn- travel-action [target pipe stays? back?]
  {:target target
   :change :travel
   :pipe   pipe
   :stays? stays?
   :back?  back?})

(defn- parse-actions
  "Reads one line of a step into the actions of one phase."
  [line]
  (let [[subject others]    (word-and-rest line)
        [operator argument] (word-and-rest others)]
    (cond
      (#{"show" "hide"} subject)
      (mapv (fn [target] {:target target, :change (keyword subject)})
            (str/split others #"\s+"))

      (= "=" operator)  (write-actions subject argument)
      (= "@" operator)  [(move-action subject argument)]
      (= ">" operator)  [(travel-action subject argument true false)]
      (= ">>" operator) [(travel-action subject argument false false)]
      (= "<" operator)  [(travel-action subject argument true true)]
      (= "<<" operator) [(travel-action subject argument false true)]

      (and operator (tones (keyword (subs operator (min 1 (count operator))))))
      [{:target subject, :change :paint, :tone (keyword (subs operator 1))}]

      :else [(problem "unknown action: " line)])))

(defn- parse-step [[header & action-lines]]
  (let [[heading detail] (str/split (subs header 4) #"\|" 2)
        stripped         (map str/trim action-lines)
        second-phase?    #(str/starts-with? % ". ")]
    {:heading (str/trim heading)
     :detail  (str/trim (or detail ""))
     :phases  [(into [] (mapcat parse-actions) (remove second-phase? stripped))
               (into []
                     (comp (filter second-phase?)
                           (map #(subs % 2))
                           (mapcat parse-actions))
                     stripped)]}))

(defn- step-line? [line]
  (or (= "step" line) (str/starts-with? line "step ")))

(defn- group-steps [lines]
  (when-let [[header & others] (seq lines)]
    (let [[mine after] (split-with (complement step-line?) others)]
      (cons (cons header mine) (lazy-seq (group-steps after))))))

(defn parse
  "Reads a drawing from its text form.
  - header: the height and the title
  - body: the lines of the body
  Returns the scene. A part that cannot be read is a map with :problem."
  [header body]
  (if-let [[[height] title] (numbers-and-rest 1 header)]
    (let [lines               (remove str/blank? body)
          [before step-lines] (split-with (complement step-line?) lines)
          caption?            #(str/starts-with? % "caption: ")]
      {:title   title
       :height  height
       :caption (some-> (first (filter caption? before))
                        (subs (count "caption: ")))
       :shapes  (mapv parse-shape (remove caption? before))
       :steps   (mapv parse-step (group-steps step-lines))})
    (problem "expected a height in: " header)))

;; Changing ------------------------------------------------------------------

(defn- apply-action
  "Changes one shape. `paths` has the points of each pipe by its name."
  [paths shape {:keys [target change] :as action}]
  (if (not= target (:name shape))
    shape
    (case change
      :show   (assoc shape :visible? true)
      :hide   (assoc shape :visible? false)
      :write  (assoc shape :text (:text action))
      :paint  (assoc shape :tone (:tone action))
      :move   (assoc shape :point (:point action))
      :travel (let [points (paths (:pipe action))]
                (assoc shape
                       :visible? (:stays? action)
                       :point (if (:back? action)
                                (first points)
                                (peek points)))))))

(defn- moments
  "The drawing at rest, at the start and after each phase of each step."
  [{:keys [shapes steps]}]
  (let [paths     (into {}
                        (keep #(when (= :pipe (:kind %)) [(:name %) (:points %)]))
                        shapes)
        phases    (for [{:keys [heading phases]} steps
                        [number actions] (map-indexed vector phases)]
                    [(str heading " (" (inc number) ")") actions])
        apply-all (fn [current actions]
                    (mapv #(reduce (partial apply-action paths) % actions)
                          current))]
    (reductions (fn [[_ current] [label actions]]
                  [label (apply-all current actions)])
                ["start" shapes]
                phases)))

;; Checking ------------------------------------------------------------------

(defn text-width
  "The width of a text, in the units of the drawing."
  [text]
  (* 12 (count text)))

(defn tag-width
  "The width of a tag. The player computes the same: see tagWidth in player.js."
  [text]
  (max 40 (+ 20 (text-width text))))

(defn- centred [[x y] width height]
  {:left   (- x (quot width 2))
   :top    (- y (quot height 2))
   :right  (+ x (quot width 2))
   :bottom (+ y (quot height 2))})

(defn- solid-boxes [{:keys [kind point text label]}]
  (case kind
    :cube          (cond-> [(centred point (max 110 (tag-width text)) 120)]
                     label (conj (centred (update point 1 + 86)
                                          (text-width label)
                                          24)))
    :tag           [(centred point (tag-width text) 34)]
    :label         [(centred point (text-width text) 24)]
    (:frame
     :pipe :arrow) []))

(defn- frame-box [{:keys [kind point width height]}]
  (when (= :frame kind)
    (let [[x y] point]
      {:left x, :top y, :right (+ x width), :bottom (+ y height)})))

(defn- overlap? [one other]
  (and (< (:left one) (:right other))
       (< (:left other) (:right one))
       (< (:top one) (:bottom other))
       (< (:top other) (:bottom one))))

(defn- inside? [inner outer]
  (and (>= (:left inner) (:left outer))
       (<= (:right inner) (:right outer))
       (>= (:top inner) (:top outer))
       (<= (:bottom inner) (:bottom outer))))

(defn- widen [amount box]
  (-> box
      (update :left - amount)
      (update :top - amount)
      (update :right + amount)
      (update :bottom + amount)))

(defn- strokes
  "The boxes around each straight part of a line, as wide as it is drawn."
  [{:keys [kind points]}]
  (when-let [thickness ({:pipe 9, :arrow 1} kind)]
    (for [[[x y] [other-x other-y]] (partition 2 1 points)]
      (widen thickness {:left   (min x other-x)
                        :top    (min y other-y)
                        :right  (max x other-x)
                        :bottom (max y other-y)}))))

(defn- blocks?
  "A pipe may pass under a tag and into a cube, but not through text. An arrow may
  not pass through anything."
  [line shape]
  (or (= :arrow (:kind line)) (= :label (:kind shape))))

(defn- layout-mistakes [height shapes]
  (let [shown   (filter :visible? shapes)
        solids  (for [shape shown, box (solid-boxes shape)] [shape box])
        borders (for [shape shown, :let [box (frame-box shape)], :when box]
                  [shape box])]
    (concat
     (for [[shape box] (concat solids borders)
           :when       (not (inside? box {:left   0
                                          :top    0
                                          :right  scene-width
                                          :bottom height}))]
       (str (:name shape) " leaves the drawing"))
     (for [[[one box] & others] (take-while seq (iterate rest solids))
           [other other-box]    others
           :when                (and (not= (:name one) (:name other))
                                     (overlap? box other-box))]
       (str (:name one) " covers " (:name other)))
     (for [line        shown
           stroke      (strokes line)
           [shape box] solids
           :when       (and (blocks? line shape)
                            (overlap? stroke (widen -3 box)))]
       (str (:name line) " crosses " (:name shape)))
     (for [[frame border] borders
           [shape box]    solids
           :when          (and (overlap? box border)
                               (not (inside? box border)))]
       (str (:name frame) " cuts " (:name shape))))))

(defn- name-mistakes [{:keys [shapes steps]}]
  (let [names   (map :name shapes)
        known   (set names)
        pipes   (into #{} (comp (filter #(= :pipe (:kind %))) (map :name)) shapes)
        actions (mapcat (comp (partial apply concat) :phases) steps)]
    (concat
     (for [{:keys [target]} actions, :when (not (known target))]
       (str "no element called " target))
     (for [{:keys [pipe]} actions, :when (and pipe (not (pipes pipe)))]
       (str "no pipe called " pipe))
     (for [[repeated amount] (frequencies names), :when (< 1 amount)]
       (str "two elements called " repeated)))))

(defn- step-mistakes [{:keys [caption steps]}]
  (cond
    (empty? steps)
    ["has no steps"]

    (and (nil? caption) (some (comp str/blank? :detail) steps))
    ["a step has no text"]

    :else []))

(defn- first-layout-mistakes
  "A mistake that stays on the screen is reported once, where it appears."
  [{:keys [height] :as scene}]
  (let [found (for [[label shapes] (moments scene)
                    mistake        (layout-mistakes height shapes)]
                [mistake label])]
    (for [[mistake [[_ label]]] (group-by first found)]
      (str label ": " mistake))))

(defn problems
  "Finds the mistakes a reader would see: elements that leave the drawing, cover
  each other or do not exist. Every step is checked, after each of its phases.
  - scene: a scene that `parse` read without a :problem
  Returns a seq of sentences, empty when the drawing is right."
  [scene]
  (let [wrong-names (name-mistakes scene)]
    (map #(str (:title scene) ": " %)
         (concat wrong-names
                 (step-mistakes scene)
                 ;; Positions mean nothing while a name is wrong.
                 (when (empty? wrong-names) (first-layout-mistakes scene))))))
