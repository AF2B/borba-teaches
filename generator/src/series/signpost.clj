(ns series.signpost
  "The README.md of an episode folder. GitHub shows it to whoever opens the
  folder, and it sends them to the animated page."
  (:require
   [series.locale :as locale]
   [series.page :as page]))

(def ^:private site-address
  "https://af2b.github.io/borba-teaches/")

(defn- address [one episode]
  (str site-address (locale/folder one) "#" (page/anchor episode)))

(defn text
  "Writes the README.md of an episode.
  - episode: a map with :language, :number, :file and :lessons"
  [{:keys [file lessons] :as episode}]
  (let [{:keys [title lede]} (locale/original lessons)]
    (str "<!-- Written by `make build`. Change lesson.txt instead. -->\n\n"
         "# " title "\n\n"
         "## ▶ [Open the animated lesson](" (address :en episode) ")\n\n"
         "[Em português](" (address :pt-BR episode) ")\n\n"
         lede "\n\n"
         "`" file "` is the code of the lesson. `lesson.txt` and "
         "`lesson.pt-BR.txt` are the sources of the page, written for the "
         "generator of the site.\n")))
