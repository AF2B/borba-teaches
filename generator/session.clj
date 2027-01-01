;; Runs the examples of one episode in a real REPL session.
;;
;; The first argument is the namespace of the episode. Standard input has the
;; commands, separated by lines with the marker. For each command it prints the
;; marker, a line with "ok" or "failed", and what the REPL would show.
(ns session
  (:require
   [clojure.main :as main]
   [clojure.string :as str]
   [clojure.test :as test])
  (:import
   (clojure.lang LineNumberingPushbackReader)
   (java.io StringReader StringWriter)))

(def ^:private marker "@@next@@")

(defn- load-episode
  "Loads the episode. A reflection warning is a mistake, so it stops the build."
  [episode]
  (let [warnings (StringWriter.)]
    (binding [*warn-on-reflection* true
              *err* warnings]
      (require episode))
    (when (str/includes? (str warnings) "Reflection warning")
      (println (str warnings))
      (System/exit 1))))

(defn- read-forms
  "Reads every form of one command."
  [text]
  (let [reader (LineNumberingPushbackReader. (StringReader. text))]
    (->> (repeatedly #(main/with-read-known (read {:eof ::end} reader)))
         (take-while #(not= ::end %))
         doall)))

(defn- phase-error
  "Marks a failure with the moment it happened, as the REPL does."
  [phase cause]
  (ex-info "" {:clojure.error/phase phase} cause))

(defn- evaluate
  "Evaluates one command and prints its value or its error."
  [text]
  (try
    (let [forms  (try (read-forms text)
                      (catch Throwable cause
                        (throw (phase-error :read-source cause))))
          values (mapv eval forms)]
      (try
        (run! prn values)
        (catch Throwable cause
          (throw (phase-error :print-eval-result cause))))
      (set! *1 (peek values))
      "ok")
    (catch Throwable cause
      (binding [*err* *out*]
        (main/repl-caught cause))
      (set! *e cause)
      "failed")))

(let [episode  (symbol (first *command-line-args*))
      commands (str/split (slurp *in*) (re-pattern (str marker "\n")))]
  (load-episode episode)
  (binding [*ns*        (the-ns episode)
            *file*      "REPL"
            *source-path* "REPL"
            *1          nil
            *e          nil
            *print-namespace-maps* true]
    (apply require main/repl-requires)
    (doseq [command commands]
      (let [printed (StringWriter.)
            status  (binding [*out*           printed
                              *err*           printed
                              test/*test-out* printed]
                      (evaluate command))]
        (println marker)
        (println status)
        (print (str printed))
        (flush))))
  (System/exit 0))
