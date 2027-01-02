(ns series.tool
  "Runs a compiler or a program and keeps what it prints."
  (:require
   [clojure.string :as str])
  (:import
   (java.io File)
   (java.util.concurrent TimeUnit)))

(set! *warn-on-reflection* true)

(def ^:private limit-seconds
  "An endless example must not stop the build forever. The first Zig program of a
  computer waits for its library to be compiled."
  300)

(defn run
  "Runs a program.
  - folder: where it runs
  - command: the program and its arguments
  - typed: what goes to its standard input
  Returns {:ok printed, :exit code}, or {:error sentence} when it takes too long."
  [folder command typed]
  (let [process (-> (ProcessBuilder. ^java.util.List command)
                    (.directory (File. (str folder)))
                    (.redirectErrorStream true)
                    .start)
        printed (future (slurp (.getInputStream process)))]
    (with-open [input (.getOutputStream process)]
      (.write input (.getBytes ^String typed "UTF-8")))
    (if (.waitFor process limit-seconds TimeUnit/SECONDS)
      {:ok (str/trimr @printed), :exit (.exitValue process)}
      (do (.destroyForcibly process)
          {:error (str "took too long: " (str/join " " command))}))))
