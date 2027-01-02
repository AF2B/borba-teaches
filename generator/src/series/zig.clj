(ns series.zig
  "Runs the examples of a Zig episode.

  Zig has no REPL, so the commands become programs: the source of the episode, a
  function that shows values, and one function for each command. All commands that
  must work share one program. One that must fail gets its own, because a compile
  error or a panic ends everything."
  (:require
   [clojure.java.io :as io]
   [clojure.string :as str]
   [series.lesson :as lesson]
   [series.tool :as tool])
  (:import
   (java.io File)))

(set! *warn-on-reflection* true)

(def ^:private marker "@@next@@\n")

(def ^:private shell-prompt "$ ")

(def ^:private from-main
  "Names a command may use without defining them, as in a main that has init."
  {"io" "init.io", "gpa" "init.gpa", "arena" "init.arena.allocator()"})

(defn- shell? [{:keys [input]}]
  (str/starts-with? input shell-prompt))

(defn- program-name
  "The file of a command that must fail."
  [{:keys [line]}]
  (str "line" line ".zig"))

(defn- split-value
  "Separates the statements of a command from the value in the end, if any."
  [text]
  (let [lines  (str/split-lines text)
        ending #(str/ends-with? (str/trimr %) ";")]
    (if (ending text)
      [text nil]
      (let [value (inc (count (take-while #(not (re-find #"^(\S.*;|\})$" %))
                                          (rest (reverse lines)))))]
        [(str/join "\n" (drop-last value lines))
         (str/join "\n" (take-last value lines))]))))

(defn- uses?
  "Whether a command uses a name that it does not define."
  [input wanted]
  (and (re-find (re-pattern (str "(?<![.\\w])" wanted "\\b(?!\\s*:)")) input)
       (not (re-find (re-pattern (str "(const|var) " wanted "\\b")) input))))

(defn function
  "The Zig function that runs one command.
  - command: a map with :line and :input"
  [{:keys [line input]}]
  (let [[statements value] (split-value (lesson/dedent input))
        given              (for [[wanted source] from-main
                                 :when (uses? input wanted)]
                             (str "const " wanted " = " source ";\n"))]
    (str "fn @\"command " line "\"(init: @\"session std\".process.Init) "
         "anyerror!void {\n"
         (if (or (seq given) (uses? input "init"))
           (str/join given)
           "_ = init;\n")
         statements "\n"
         (when value (str "@\"session answer\"(\n" value "\n);\n"))
         "}\n")))

(defn- program
  "A whole file that runs some commands after the source of the episode."
  [source commands]
  (str (str/replace source "pub fn main(" "fn @\"episode main\"(")
       "\n" (slurp "generator/session.zig") "\n"
       (str/join "\n" (map function commands))
       "\npub fn main(init: @\"session std\".process.Init) !void {\n"
       (str/join (for [{:keys [line]} commands]
                   (str "@\"session print\"(\"@@next@@\\n\", .{});\n"
                        "try @\"command " line "\"(init);\n"
                        "@\"session print\"(\"\\n\", .{});\n")))
       (when (empty? commands) "_ = init;\n")
       "}\n"))

(defn- clean
  "Hides what changes from one run or computer to another."
  [^File folder printed]
  (-> printed
      (str/replace (str folder "/") "")
      (str/replace #"thread \d+ panic" "panic")
      (str/replace #"(?m)^(.*\d+:\d+): 0x[0-9a-f]+ in " "$1: in ")
      (str/replace #"/[^\s:]*/lib/(std|compiler)/" "lib/$1/")
      (str/replace #"0x[0-9a-f]{6,}" "0x...")
      (str/replace #"@[0-9a-f]{6,}" "@...")
      (str/replace #"addr: [0-9a-f]+" "addr: ...")
      (str/replace #" \d+[a-z]+ MaxRSS:\S+" "")
      (str/replace #"\b(line\d+|session)\.(?!zig)" "")
      str/trimr))

(defn failure
  "The part of a failure that matters: the message and the line of code. The rest
  goes after an empty line.
  - file: the program that failed
  - printed: what the compiler or the program said"
  [file printed]
  (let [lines   (str/split-lines printed)
        place   (str file ":")
        message (or (first (filter #(re-find #"(^|: )(error|panic): " %) lines))
                    (first lines))
        mine    (drop-while #(not (str/starts-with? % place)) lines)
        code    (take 2 (rest mine))]
    (str (str/replace message #"^\S+:\d+:\d+: " "")
         (when (str/includes? (str (second code)) "^")
           (let [indent (count (re-find #"^ *" (first code)))]
             (str/join (map #(str "\n    " (subs % (min indent (count %))))
                            code))))
         "\n\n" (str/join "\n" lines))))

(def ^:private work-folder
  "Where the episodes are copied to and run. It is not in git."
  (.getAbsoluteFile (io/file ".zig-cache")))

(def ^:private zig
  "The command that starts Zig. A panic aborts the program, and the system must
  not keep a copy of its memory. What Zig compiles stays in a place of its own,
  because a program from another folder would show other paths."
  ["sh" "-c"
   (str "ulimit -c 0; export ZIG_GLOBAL_CACHE_DIR=\"$1\"; shift; "
        "exec zig \"$@\"")
   "zig"
   (str (io/file work-folder "compiled"))])

(defn- run-zig [folder & arguments]
  (let [{:keys [ok] :as result} (tool/run folder (into zig arguments) "")]
    (cond-> result
      ok (assoc :ok (clean folder ok)))))

(defn without-library
  "Leaves out of a failure the parts that speak of the code of Zig itself, which
  come in groups of three lines.
  - printed: what a failed command said"
  [printed]
  (-> printed
      (str/replace #"(?m)^lib/(std|compiler)/.*\n.*\n.*(\n|$)" "")
      (str/replace #"(?m)^error: the following test command (.*\n?)*" "")))

(defn- run-shell
  "Runs a command line such as '$ zig test episode01.zig'."
  [folder {:keys [input]}]
  (let [words (str/split (subs input (count shell-prompt)) #"\s+")]
    (if (= "zig" (first words))
      (let [{:keys [ok exit] :as result} (apply run-zig folder (rest words))]
        (cond-> result
          (and ok (not (zero? exit))) (assoc :ok (without-library ok))))
      {:error (str "only zig runs here: " input)})))

(defn- run-alone
  "Runs one command that must fail."
  [folder source {:keys [input] :as command}]
  (let [file (program-name command)]
    (spit (io/file folder file) (program source [command]))
    (let [{:keys [ok error exit]} (run-zig folder "run" file)]
      (cond
        error        {:failed? true, :printed error}
        (zero? exit) {:failed? false, :printed (str "it worked: " input)}
        :else        {:failed? true, :printed (failure file ok)}))))

(defn- run-together
  "Runs the commands that must work. Returns {:ok answers} or {:error printed}."
  [folder source commands]
  (spit (io/file folder "session.zig") (program source commands))
  (let [{:keys [ok error exit]} (run-zig folder "run" "session.zig")]
    (if (or error (not (zero? exit)))
      {:error (or error ok)}
      {:ok (for [printed (rest (str/split (str ok "\n")
                                          (re-pattern marker) -1))]
             {:failed? false, :printed (str/trimr printed)})})))

(defn- delete-tree [folder]
  (run! #(.delete ^File %) (reverse (file-seq folder))))

(defn- with-copy
  "Calls `work` with a folder that has every file of the episode. The folder is
  always the same: Zig reuses what it compiled before, and a panic shows the code
  only if the file is still where it was.
  - episode: a map with :folder and :files
  - work: a function of the folder"
  [{:keys [files], from :folder} work]
  (let [folder (io/file work-folder "episodes" (.getName (io/file from)))]
    (try
      (delete-tree folder)
      (doseq [[path content] files
              :let           [file (io/file folder path)]]
        (io/make-parents file)
        (spit file content))
      (work folder)
      (finally
        (delete-tree folder)))))

(defn answers
  "Runs the commands of a lesson.
  - episode: a map with :folder, :source and :files
  - commands: what the lesson types, in order
  Returns {:ok answers in the same order}, or {:error sentence}."
  [{:keys [source] :as episode} commands]
  (with-copy episode
    (fn [folder]
      (let [{shells true, others false} (group-by shell? commands)
            {alone true, together false} (group-by (comp boolean :must-fail?) others)
            {:keys [ok error]} (run-together folder source together)]
        (if error
          {:error error}
          {:ok (mapv (merge (zipmap together ok)
                            (into {} (for [command alone]
                                       [command (run-alone folder source
                                                           command)]))
                            (into {} (for [command shells
                                           :let [{:keys [ok error exit]}
                                                 (run-shell folder command)]]
                                       [command {:failed? (not= 0 exit)
                                                 :printed (or error ok)}])))
                     commands)})))))

(defn output
  "Runs a whole episode, as a reader would.
  - episode: a map with :folder, :file and :files
  Returns {:ok printed}, or {:error sentence}."
  [{:keys [file] :as episode}]
  (with-copy episode
    (fn [folder]
      (let [{:keys [ok error exit]} (run-zig folder "run" file)]
        (if (= 0 exit) {:ok ok} {:error (or error ok)})))))
