(ns series.page
  "Turns the episodes into one HTML page."
  (:require
   [clojure.data.json :as json]
   [clojure.string :as str]
   [series.lesson :as lesson]
   [series.scene :as scene]))

(set! *warn-on-reflection* true)

(def language-name
  "How each language is written."
  {:zig     "Zig"
   :lean    "Lean"
   :clojure "Clojure"})

(def ^:private error-lines
  "An error message can be long; the first lines say what is wrong."
  8)

;; Text ----------------------------------------------------------------------

(defn escape
  "Makes a text safe inside HTML, attributes included.
  - text: any text"
  [text]
  (str/escape text {\& "&amp;", \< "&lt;", \> "&gt;", \" "&quot;"}))

(defn- between-marks
  "Wraps every second piece of a text that a mark separates."
  [text mark wrap plain]
  (->> (str/split text (re-pattern (str "\\Q" mark "\\E")) -1)
       (map-indexed (fn [index piece] ((if (odd? index) wrap plain) piece)))
       str/join))

(defn inline
  "Plain text to HTML, with `code`, *emphasis* and [links](address).
  - text: a line of a lesson"
  [text]
  (let [links    #(str/replace % #"\[([^\]]*)\]\(([^)]*)\)" "<a href=\"$2\">$1</a>")
        emphasis #(links (between-marks (escape %)
                                        "*"
                                        (fn [piece] (str "<em>" piece "</em>"))
                                        identity))]
    (between-marks text "`" #(str "<code>" (escape %) "</code>") emphasis)))

;; Drawings ------------------------------------------------------------------

(def ^:private draw-order
  "Who is drawn first, and so stays behind."
  [:frame :pipe :arrow :cube :label :tag])

(defn- place [[x y]]
  (str " data-x=\"" x "\" data-y=\"" y
       "\" transform=\"translate(" x " " y ")\""))

(defn- route [points]
  (str "M" (str/join " " (map (fn [[x y]] (str x "," y)) points))))

(def ^:private cube-faces
  (str "<path class=\"up\" d=\"M0-60 55-32 0-4-55-32Z\"/>"
       "<path class=\"near\" d=\"M-55-32 0-4V60L-55 32Z\"/>"
       "<path class=\"far\" d=\"M55-32 0-4V60L55 32Z\"/>"))

(defn- shape-content [{:keys [kind text label width height points]}]
  (case kind
    :cube  (str cube-faces
                "<g class=\"plate\"><rect y=\"-13\" height=\"34\"/><text y=\"4\">"
                (escape text)
                "</text></g>"
                (when label
                  (str "<text class=\"name\" y=\"86\">" (escape label) "</text>")))
    :tag   (str "<rect y=\"-17\" height=\"34\"/><text>" (escape text) "</text>")
    :label (str "<text>" (escape text) "</text>")
    :frame (str "<rect width=\"" width "\" height=\"" height
                "\"/><text x=\"2\" y=\"-14\">" (escape text) "</text>")
    :pipe  (let [line (str "<path d=\"" (route points) "\"/>")]
             (str line line))
    :arrow (str "<path d=\"" (route points) "\" marker-end=\"url(#tip)\"/>")))

(defn- shape-mark [{:keys [kind tone visible? point] :as shape}]
  (str "<g class=\"" (name kind) " " (name tone)
       "\" data-id=\"" (escape (:name shape)) "\""
       (when-not visible? " style=\"opacity:0\"")
       (when point (place point))
       ">"
       (shape-content shape)
       "</g>"))

(defn- action-value
  "An action as the player reads it."
  [{:keys [target change text tone point pipe stays? back?]}]
  (into {"on" target}
        (case change
          :show   {"show" true}
          :hide   {"show" false}
          :write  {"text" text}
          :paint  {"tone" (name tone)}
          :move   {"to" point}
          :travel (cond-> {"pipe" pipe, "stays" stays?}
                    back? (assoc "back" true)))))

(defn- step-value [{:keys [heading detail phases]}]
  {"words"  (count (re-seq #"\S+" (str heading " " detail)))
   "phases" (map #(map action-value %) phases)})

(defn- drawing [words {:keys [title height caption shapes steps]}]
  (let [silent?     (every? (comp str/blank? :detail) steps)
        plain       #(str/replace % #"[`*]" "")
        description (->> (when-not silent?
                           (for [{:keys [heading detail]} steps]
                             (str heading ": " detail)))
                         (concat [title caption])
                         (remove nil?)
                         (map plain)
                         (str/join " "))
        script      (json/write-str (map step-value steps)
                                    :escape-slash false
                                    :escape-unicode false)
        step-item   (fn [{:keys [heading detail]}]
                      (str "<li><button type=\"button\"><strong>"
                           (inline heading) "</strong>" (inline detail)
                           "</button></li>"))]
    (str "<div class=\"lab" (when silent? " silent")
         "\"><figure><div class=\"bar\"><h3>" (inline title)
         "</h3><button class=\"toggle\" type=\"button\">" (:pause words)
         "</button></div>"
         "<svg viewBox=\"0 0 " scene/scene-width " " height
         "\" role=\"img\" aria-label=\"" (escape description)
         "\" data-steps=\"" (escape script) "\">"
         (str/join (map shape-mark (sort-by #(.indexOf ^java.util.List draw-order
                                                       (:kind %))
                                            shapes)))
         "</svg>"
         (when caption (str "<figcaption>" (inline caption) "</figcaption>"))
         "</figure>"
         (when-not silent?
           (str "<ol class=\"steps\">" (str/join (map step-item steps)) "</ol>"))
         "</div>\n")))

;; Blocks --------------------------------------------------------------------

(defn- shown-error [words printed]
  (let [lines (str/split-lines printed)
        kept  (take error-lines (take-while (complement str/blank?) lines))]
    (str "<b class=\"no\">" (escape (str/join "\n" kept)) "</b>"
         (when (< (count kept) (count lines))
           (str "\n<i>" (:cut words) "</i>")))))

(defn- shown-input
  "The code of Zig appears without the margin of its lines in the lesson."
  [language input]
  (if (= :zig language) (lesson/dedent input) input))

(defn- answer
  "A command and what the tool printed."
  [{:keys [language answers words]} {:keys [line input must-fail?]}]
  (let [printed (answers line)
        typed   (map escape (str/split-lines (shown-input language input)))
        prompts (case language
                  :clojure (cons "<i>user=&gt;</i> " (repeat "       "))
                  (:lean :zig) (repeat ""))]
    (str (str/join "\n" (map str prompts typed))
         (cond
           (str/blank? printed) ""
           must-fail?           (str "\n" (shown-error words printed))
           :else                (str "\n<b>" (escape printed) "</b>")))))

(defn- way-row [{:keys [declarations] :as episode}
                {:keys [usage declaration example] :as way}]
  (let [code (remove nil? [(some-> declaration declarations escape)
                           (when example (answer episode example))])]
    (str "<div><div><h3>" (inline (:name way)) "</h3><p>" (inline usage)
         "</p></div><pre>" (str/join "\n\n" code) "</pre></div>")))

(defn- block [{:keys [declarations files words] :as episode} part]
  (case (:type part)
    :heading    (str "<h2>" (inline (:text part)) "</h2>\n")
    :subheading (str "<h3>" (inline (:text part)) "</h3>\n")
    :paragraph  (str "<p>" (inline (:text part)) "</p>\n")
    :drawing    (drawing words (:scene part))
    :code       (str "<pre>"
                     (escape (str/join "\n\n" (map declarations (:names part))))
                     "</pre>\n")
    :file       (str "<h3><code>" (escape (:path part)) "</code></h3>\n<pre>"
                     (escape (str/trim (files (:path part)))) "</pre>\n")
    :run        (str "<pre>"
                     (str/join "\n" (map #(answer episode %) (:commands part)))
                     "</pre>\n")
    :reading    (str "<dl class=\"read\">"
                     (str/join (for [{:keys [code meaning]} (:rows part)]
                                 (str "<div><dt>" (escape code) "</dt><dd>"
                                      (inline meaning) "</dd></div>")))
                     "</dl>\n")
    :ways       (str "<div class=\"forms\">"
                     (str/join (map #(way-row episode %) (:rows part)))
                     "</div>\n")
    :columns    (str "<div class=\"pair\"><div>"
                     (str/join (map #(block episode %) (:left part)))
                     "</div><div>"
                     (str/join (map #(block episode %) (:right part)))
                     "</div></div>\n")))

;; Pages ---------------------------------------------------------------------

(defn anchor
  "The name of the page of an episode in the address, such as lean-07.
  - episode: a map with :language and :number"
  [{:keys [language number]}]
  (format "%s-%02d" (name language) number))

(defn after-anchor
  "The address of what comes after the episodes of a language.
  - language: :zig, :lean or :clojure"
  [language]
  (str (name language) "-next"))

(defn entry
  "An episode as an item of a list, with a link to its page.
  - episode: a map with :language, :number and :lesson"
  [{:keys [number lesson] :as episode}]
  (str "<li><a href=\"#" (anchor episode) "\"><span>" (format "%02d" number)
       "</span><strong>" (escape (:topic lesson)) "</strong>"
       (inline (:title lesson)) "</a></li>\n"))

(defn- how-to-run
  "Where to save an episode and what to type. Without a project file, Clojure looks
  for code in the folder src."
  [{:keys [language file]}]
  (case language
    :clojure [(str "src/" file)
              (str "clojure -M -m " (str/replace file #"\.clj$" ""))]
    :lean    [file (str "lean " file)]
    :zig     [file (str "zig run " file)]))

(defn- whole-file [{:keys [source printed words] :as episode}]
  (let [[path command] (how-to-run episode)
        line           (fn [text]
                         (if (re-find #"^\s*(;|--|/-|//)" text)
                           (str "<i>" (escape text) "</i>")
                           (escape text)))]
    (str "<section class=\"band\"><div class=\"in\">\n"
         "<div class=\"bar\"><h2>" (:whole-file words) "</h2>"
         "<button class=\"copy\" type=\"button\">" (:copy words)
         "</button></div>\n"
         "<p>" (inline (format (:save-as words) path command)) "</p>\n"
         "<pre class=\"source\">"
         (str/join "\n" (map line (str/split-lines (str/trim source))))
         "</pre>\n"
         (if (str/blank? printed)
           (str "<p class=\"soft\">" (:silent words) "</p>\n")
           (str "<h3 class=\"after\">" (:output words) "</h3>\n<pre><b>"
                (escape printed)
                "</b></pre>\n"))
         "</div></section>\n")))

(defn- neighbour [episodes {:keys [language number words]} label offset]
  (let [wanted (+ number offset)
        other  (first (filter #(and (= language (:language %))
                                    (= wanted (:number %)))
                              episodes))
        [address label text]
        (cond
          other         [(anchor other) label (:topic (:lesson other))]
          (pos? offset) [(after-anchor language)
                         (:after-last words)
                         (:next-steps words)]
          :else         [(name language)
                         (:before-first words)
                         (format (:roadmap-of words) (language-name language))])]
    (str "<a href=\"#" address "\"><span>" label "</span>" (escape text)
         "</a>")))

(defn- page [episodes {:keys [language number lesson words] :as episode}]
  (let [topic (escape (:topic lesson))]
    (str "<template id=\"" (anchor episode) "\" data-title=\"" topic "\">\n"
         "<section class=\"band\"><div class=\"in\">\n"
         "<p class=\"where\"><a href=\"#" (name language) "\">"
         (format (:from-zero words) (language-name language)) "</a>, EP "
         (format "%02d" number) ": " topic "</p>\n"
         "<h1>" (inline (:title lesson)) "</h1>\n"
         "<p class=\"lede\">" (inline (:lede lesson)) "</p>\n"
         (str/join (map #(block episode %) (:blocks lesson)))
         "</div></section>\n"
         (whole-file episode)
         "<nav class=\"band next\"><div class=\"in\">"
         (neighbour episodes episode (:previous words) -1)
         (neighbour episodes episode (:next words) 1)
         "</div></nav>\n"
         "</template>\n")))

(def ^:private showcase-place
  "The episode whose first drawing plays on the home page."
  {:language :zig, :number 49})

(defn showcase
  "The drawing of the home page. It throws when no episode has it.
  - words: the texts of the interface in the language of the site
  - episodes: maps with :language, :number and :lesson"
  [words episodes]
  (let [scene (->> episodes
                   (filter #(= showcase-place
                               (select-keys % [:language :number])))
                   (mapcat (comp :blocks :lesson))
                   (some :scene))]
    (when-not scene
      (throw (ex-info "the drawing of the home page does not exist"
                      showcase-place)))
    (drawing words scene)))

(defn- fill
  "Puts each part where the text has its mark, such as {{style}}. It reads the
  text once: a mark inside a lesson stays as it was written."
  [text content]
  (str/replace text
               #"\{\{([a-z-]+)\}\}"
               (fn [[mark part]] (get content (keyword part) mark))))

(defn site
  "The whole site in one language, as one document that needs no other file.
  - assets: a map with :shell, :home, :style, :player, :showcase and :roadmap. The
    shell and the home page have marks where the other parts go
  - words: the texts of the interface in the language of the site
  - episodes: maps with :language, :number, :file, :source, :files, :printed,
    :lesson, :words, :declarations by name and :answers by line"
  [{:keys [shell home] :as assets} words episodes]
  (let [pages (str/join (map #(page episodes %) episodes))]
    (fill shell
          (merge (update-vals words escape)
                 (select-keys assets [:style :player :roadmap])
                 {:home     (fill home assets)
                  :episodes pages}))))
