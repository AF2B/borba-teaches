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

(defn- stage-item [episodes position {:keys [title learn project ready sources]
                                      [from to :as range?] :episodes}]
  (let [inside (filter #(and range? (<= from (:number %) to)) episodes)]
    (str "<li><div><h3>" position ". " (page/inline title) "</h3>"
         (when range?
           (format "<p class=\"soft\">Episódios %02d a %02d</p>" from to))
         "</div><div>\n"
         "<p>" (page/inline learn) "</p>\n"
         (when range?
           (str "<ol class=\"list\">\n"
                (str/join (map page/entry inside))
                "</ol>\n"))
         (line "Projeto" project)
         (line "Pronto quando" ready)
         (line "Onde estudar" sources)
         "</div></li>\n")))

(defn- stage-list [episodes first-position stages]
  (str "<ol class=\"stages\">\n"
       (str/join (map-indexed #(stage-item episodes (+ first-position %1) %2)
                              stages))
       "</ol>\n"))

(defn- switch
  "The way from one roadmap to another."
  [roadmaps current]
  (str "<nav class=\"switch\" aria-label=\"Escolher a linguagem\">"
       (str/join (for [{:keys [language]} roadmaps]
                   (str "<a href=\"#" (name language) "\""
                        (when (= current language) " aria-current=\"page\"")
                        ">" (page/language-name language) "</a>")))
       "</nav>\n"))

(defn- language-page [roadmaps episodes {:keys [language title lede stages later]}]
  (let [own   (filter #(= language (:language %)) episodes)
        label (page/language-name language)]
    (str "<template id=\"" (name language) "\" data-title=\"Roadmap de " label
         "\">\n<section class=\"band\"><div class=\"in\">\n"
         (switch roadmaps language)
         "<h1>" (page/inline title) "</h1>\n"
         "<p class=\"lede\">" (page/inline lede) "</p>\n"
         "<p><a class=\"go\" href=\"#" (page/anchor {:language language, :number 1})
         "\">Começar pelo episódio 1</a></p>\n"
         (stage-list own 1 stages)
         "</div></section>\n"
         "<section class=\"band\" id=\"" (page/after-anchor language)
         "\"><div class=\"in\">\n"
         "<h2>Depois dos episódios</h2>\n"
         "<p>Agora é com você e com outras fontes. Cada etapa usa a anterior.</p>\n"
         (stage-list own (inc (count stages)) later)
         "</div></section>\n</template>\n")))

(defn- choice [{:keys [language choose stages]}]
  (let [[_ last-episode] (:episodes (peek stages))
        label            (page/language-name language)]
    (str "<li><a href=\"#" (name language) "\"><div><strong>" label "</strong>"
         "<span>" (page/inline choose) "</span>"
         "<small>" last-episode " episódios em " (count stages) " etapas</small>"
         "<b>Abrir o roadmap de " label "</b></div>\n<ol>"
         (str/join (map #(str "<li>" (page/inline (:title %)) "</li>") stages))
         "</ol></a></li>\n")))

(defn- choice-page [roadmaps]
  (str "<template id=\"roadmap\" data-title=\"Roadmap\">\n"
       "<section class=\"band\"><div class=\"in\">\n"
       "<h1>Escolha a linguagem e siga o caminho</h1>\n"
       "<p class=\"lede\">Cada roadmap diz o que aprender, em quais episódios, "
       "o que construir e como saber que você está pronto para seguir.</p>\n"
       "<ol class=\"choices\">\n" (str/join (map choice roadmaps)) "</ol>\n"
       "</div></section>\n"
       "<section class=\"band\"><div class=\"in\">\n"
       "<h2>Está em dúvida?</h2>\n"
       "<p>Comece por Zig. É a série mais completa, e nela você vê o que as "
       "outras linguagens fazem por você.</p>\n"
       "<h2>Depois das três</h2>\n"
       "<p>Um sistema pequeno com serviço em Clojure, a regra mais crítica "
       "provada em Lean e, em Zig, a parte que uma medição mostrar lenta. Ao "
       "lado, um documento curto com três listas: o que foi provado, o que foi "
       "testado e o que se supõe.</p>\n"
       (line "Pronto quando"
             (str "outra pessoa roda tudo com `make` e entende os limites da "
                  "garantia lendo uma página."))
       "</div></section>\n</template>\n"))

(defn pages
  "Writes the page that offers the languages and one roadmap for each.
  - roadmaps: what assets/roadmap.edn holds, in the order of the site
  - episodes: maps with :language, :number and :lesson"
  [roadmaps episodes]
  (str (choice-page roadmaps)
       (str/join (map #(language-page roadmaps episodes %) roadmaps))))
