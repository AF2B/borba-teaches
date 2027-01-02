(ns series.roadmap
  "The page that offers the languages, and the roadmap of each one: what to
  learn, in which episodes, and how to know that it was learned."
  (:require
   [clojure.string :as str]
   [series.page :as page]))

(set! *warn-on-reflection* true)

(defn- line
  "A paragraph that starts with its name, or nothing without a text."
  [label text]
  (when text
    (str "<p><strong>" label ":</strong> " (page/inline text) "</p>\n")))

(defn- stage-item [words
                   episodes
                   position
                   {:keys                 [title learn project ready sources]
                    [from to :as range?] :episodes}]
  (let [inside (filter #(and range? (<= from (:number %) to)) episodes)]
    (str "<li><div><h3>" position ". " (page/inline title) "</h3>"
         (when range?
           (str "<p class=\"soft\">" (format (:episode-range words) from to) "</p>"))
         "</div><div>\n"
         "<p>" (page/inline learn) "</p>\n"
         (when range?
           (str "<ol class=\"list\">\n"
                (str/join (map page/entry inside))
                "</ol>\n"))
         (line (:project words) project)
         (line (:ready words) ready)
         (line (:sources words) sources)
         "</div></li>\n")))

(defn- stage-list [words episodes first-position stages]
  (str "<ol class=\"stages\">\n"
       (str/join (map-indexed
                  #(stage-item words episodes (+ first-position %1) %2)
                  stages))
       "</ol>\n"))

(defn- switch
  "The way from one roadmap to another."
  [words roadmaps current]
  (str "<nav class=\"switch\" aria-label=\"" (:choose-language words) "\">"
       (str/join (for [{:keys [language]} roadmaps]
                   (str "<a href=\"#" (name language) "\""
                        (when (= current language) " aria-current=\"page\"")
                        ">" (page/language-name language) "</a>")))
       "</nav>\n"))

(defn- language-page [words
                      roadmaps
                      episodes
                      {:keys [language title lede stages later]}]
  (let [own (filter #(= language (:language %)) episodes)]
    (str "<template id=\"" (name language) "\" data-title=\""
         (format (:roadmap-of words) (page/language-name language))
         "\">\n<section class=\"band\"><div class=\"in\">\n"
         (switch words roadmaps language)
         "<h1>" (page/inline title) "</h1>\n"
         "<p class=\"lede\">" (page/inline lede) "</p>\n"
         "<p><a class=\"go\" href=\"#" (page/anchor {:language language, :number 1})
         "\">" (:start-first words) "</a></p>\n"
         (stage-list words own 1 stages)
         "</div></section>\n"
         "<section class=\"band\" id=\"" (page/after-anchor language)
         "\"><div class=\"in\">\n"
         "<h2>" (:later-title words) "</h2>\n"
         "<p>" (:later-lede words) "</p>\n"
         (stage-list words own (inc (count stages)) later)
         "</div></section>\n</template>\n")))

(defn- choice [words {:keys [language choose stages]}]
  (let [[_ last-episode] (:episodes (peek stages))
        label            (page/language-name language)]
    (str "<li><a href=\"#" (name language) "\"><div><strong>" label "</strong>"
         "<span>" (page/inline choose) "</span>"
         "<small>" (format (:roadmap-size words) last-episode (count stages))
         "</small>"
         "<b>" (format (:open-roadmap words) label) "</b></div>\n<ol>"
         (str/join (map #(str "<li>" (page/inline (:title %)) "</li>") stages))
         "</ol></a></li>\n")))

(defn- choice-page [words roadmaps]
  (str "<template id=\"roadmap\" data-title=\"Roadmap\">\n"
       "<section class=\"band\"><div class=\"in\">\n"
       "<h1>" (:choice-title words) "</h1>\n"
       "<p class=\"lede\">" (:choice-lede words) "</p>\n"
       "<ol class=\"choices\">\n"
       (str/join (map #(choice words %) roadmaps))
       "</ol>\n"
       "</div></section>\n"
       "<section class=\"band\"><div class=\"in\">\n"
       "<h2>" (:doubt-title words) "</h2>\n"
       "<p>" (:doubt words) "</p>\n"
       "<h2>" (:together-title words) "</h2>\n"
       "<p>" (:together words) "</p>\n"
       (line (:ready words) (:together-ready words))
       "</div></section>\n</template>\n"))

(defn pages
  "Writes the page that offers the languages and one roadmap for each.
  - words: the texts of the interface in the language of the site
  - roadmaps: what roadmap.edn holds, in the order of the site
  - episodes: maps with :language, :number and :lesson"
  [words roadmaps episodes]
  (str (choice-page words roadmaps)
       (str/join (map #(language-page words roadmaps episodes %) roadmaps))))
