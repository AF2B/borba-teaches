(ns series.page-test
  "Checks what every page must have, and that text never becomes HTML."
  (:require
   [clojure.string :as str]
   [clojure.test :refer [deftest is testing]]
   [clojure.test.check.clojure-test :refer [defspec]]
   [clojure.test.check.generators :as gen]
   [clojure.test.check.properties :as prop]
   [series.lesson :as lesson]
   [series.page :as page]))

(set! *warn-on-reflection* true)

(def ^:private logo
  "The mark of the author. It never depends on the title of the site."
  (str "<a class=\"logo\" href=\"#home\" aria-label=\"BORBA, início\">"
       "BORBA<span>.</span></a>"))

(def ^:private contacts
  ["https://github.com/AF2B"
   "https://gitlab.com/andre.borbaaf2b"
   "https://codeberg.org/Borba"
   "mailto:andre.borbaaf2b@gmail.com"])

(defn- empty-site [shell]
  (page/site {:shell    shell
              :style    ""
              :player   ""
              :showcase ""
              :roadmap  ""}
             []))

(defn- shell []
  (slurp "assets/shell.html"))

(defn- between [start end text]
  (-> text
      (str/split (re-pattern start) 2)
      second
      (str/split (re-pattern end) 2)
      first))

(deftest logo-comes-first-in-the-header
  (let [renamed (str/replace (shell) "Zig, Lean e Clojure do zero" "Another title")
        header  (between "<header>" "</header>" (empty-site renamed))]
    (is (str/starts-with? (str/trim header) logo))))

(deftest footer-has-every-contact
  (let [footer (between "<footer>" "</footer>" (empty-site (shell)))]
    (doseq [contact contacts]
      (is (str/includes? footer contact)))))

(deftest every-mark-of-the-shell-is-filled
  (is (not (str/includes? (empty-site (shell)) "{{"))))

(deftest header-offers-zig-first-then-lean-then-clojure
  (let [header (between "<header>" "</header>" (empty-site (shell)))]
    (is (= ["home" "zig" "lean" "clojure" "roadmap"]
           (map second (re-seq #"href=\"#([a-z]+)\"" header))))))

(deftest home-page-has-its-drawing
  (let [text (slurp "zig/49-key-value-store/lesson.txt")]
    (is (str/includes? (page/showcase [{:language :zig
                                        :number   49
                                        :lesson   (lesson/parse text)}])
                       "<svg"))
    (is (thrown? clojure.lang.ExceptionInfo (page/showcase [])))))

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
