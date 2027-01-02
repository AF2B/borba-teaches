(ns series.page-test
  "Checks what every page must have, and that text never becomes HTML."
  (:require
   [clojure.edn :as edn]
   [clojure.string :as str]
   [clojure.test :refer [deftest is testing]]
   [clojure.test.check.clojure-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]
   [series.lesson :as lesson]
   [series.locale :as locale]
   [series.page :as page]))

(set! *warn-on-reflection* true)

(def ^:private logo
  "The mark of the author. It never depends on the title of the site."
  #"^<a class=\"logo\" href=\"#home\" aria-label=\"BORBA, [^\"]+\">BORBA<span>\.</span></a>")

(def ^:private contacts
  ["https://github.com/AF2B"
   "https://gitlab.com/andre.borbaaf2b"
   "https://codeberg.org/Borba"
   "mailto:andre.borbaaf2b@gmail.com"])

(defn- own-file
  "A file that each human language has."
  [one file-name]
  (slurp (str "assets/" (name one) "/" file-name)))

(defn- words [one]
  (edn/read-string (own-file one "words.edn")))

(defn- empty-site
  "The site of a human language, without episodes."
  [one & {:as other-words}]
  (page/site {:shell    (slurp "assets/shell.html")
              :home     (own-file one "home.html")
              :style    ""
              :player   ""
              :showcase ""
              :roadmap  ""}
             (merge (words one) other-words)
             []))

(defn- between [start end text]
  (-> text
      (str/split (re-pattern start) 2)
      second
      (str/split (re-pattern end) 2)
      first))

(defn- header [html]
  (str/trim (between "<header>" "</header>" html)))

(deftest logo-comes-first-in-the-header
  (doseq [one locale/locales]
    (is (re-find logo (header (empty-site one :title "Another title"))))))

(deftest footer-has-every-contact
  (doseq [one     locale/locales
          :let    [footer (between "<footer>" "</footer>" (empty-site one))]
          contact contacts]
    (is (str/includes? footer contact))))

(deftest every-mark-of-the-shell-is-filled
  (doseq [one locale/locales]
    (is (not (str/includes? (empty-site one) "{{")))))

(deftest header-offers-zig-first-then-lean-then-clojure
  (doseq [one locale/locales]
    (is (= ["home" "zig" "lean" "clojure" "roadmap"]
           (map second
                (re-seq #"href=\"#([a-z]+)\"" (header (empty-site one))))))))

(deftest header-changes-the-human-language
  (doseq [[one address other] [[:en "pt-BR/" "pt-BR"]
                               [:pt-BR "../" "en"]]
          :let                [html (empty-site one)]]
    (is (str/includes? html (str "<html lang=\"" (name one) "\">")))
    (is (str/includes? (header html)
                       (str "<a class=\"language\" href=\"" address
                            "\" hreflang=\"" other "\"")))))

(deftest both-languages-have-the-same-texts
  (let [[original & others] (map words locale/locales)
        marks               #(re-seq #"%\d*[sd]" (str %))]
    (doseq [translation others]
      (is (= (set (keys original)) (set (keys translation))))
      (is (= (update-vals original marks) (update-vals translation marks))))))

(deftest both-home-pages-lead-to-the-same-places
  (is (apply = (map #(re-seq #"href=\"[^\"]+\"" (own-file % "home.html"))
                    locale/locales))))

(deftest home-page-has-its-drawing
  (doseq [one  locale/locales
          :let [text (slurp (str "zig/49-key-value-store/"
                                 (locale/lesson-file one)))]]
    (is (str/includes? (page/showcase (words one)
                                      [{:language :zig
                                        :number   49
                                        :lesson   (lesson/parse text)}])
                       "<svg"))
    (is (thrown? clojure.lang.ExceptionInfo (page/showcase (words one) [])))))

(deftest inline-marks
  (testing "code is not read as emphasis"
    (is (= "<code>*out*</code> e <em>isto</em>"
           (page/inline "`*out*` e *isto*"))))
  (testing "a link keeps its address"
    (is (= "ver <a href=\"#roadmap\">roadmap</a>."
           (page/inline "ver [roadmap](#roadmap).")))))

(defspec text-from-a-lesson-never-becomes-a-tag 200
  (prop/for-all [symbols (gen/vector (gen/elements "<>&\"ab "))]
                (not (re-find #"[<>]" (page/inline (str/join symbols))))))
