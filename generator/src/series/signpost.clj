(ns series.signpost
  "The README.md of an episode folder. GitHub shows it to whoever opens the
  folder, and it sends them to the animated page."
  (:require
   [series.page :as page]))

(def ^:private site-address
  "https://af2b.github.io/borba-teaches/")

(defn text
  "Writes the README.md of an episode.
  - episode: a map with :language, :number, :file and :lesson"
  [{:keys [file lesson] :as episode}]
  (str "<!-- Written by `make build`. Change lesson.txt instead. -->\n\n"
       "# " (:title lesson) "\n\n"
       "## ▶ [Abrir a aula animada](" site-address "#" (page/anchor episode)
       ")\n\n"
       (:lede lesson) "\n\n"
       "`" file "` é o código da aula. `lesson.txt` é a fonte da página, "
       "escrita para o gerador do site.\n"))
