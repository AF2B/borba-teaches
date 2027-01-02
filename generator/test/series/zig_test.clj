(ns series.zig-test
  "Checks how the commands of a Zig lesson become programs."
  (:require
   [clojure.string :as str]
   [clojure.test :refer [deftest is testing]]
   [series.snippet :as snippet]
   [series.zig :as zig]))

(set! *warn-on-reflection* true)

(def ^:private source
  "const std = @import(\"std\");

/// Two times a number.
fn double(number: u32) u32 {
    return number * 2;
}

const Box = struct {
    size: u32,

    fn grow(self: *Box) void {
        self.size += 1;
    }
};

test \"doubles\" {
    try std.testing.expectEqual(4, double(2));
}

pub fn main() void {}
")

(deftest the-last-line-without-a-semicolon-is-the-value
  (let [written (zig/function {:line 7, :input "const a = 1;\na + 1"})]
    (is (str/includes? written "const a = 1;\n"))
    (is (str/includes? written "@\"session answer\"(\na + 1\n);"))))

(deftest a-command-without-a-value-shows-none
  (is (not (str/includes? (zig/function {:line 7, :input "work();"})
                          "session answer"))))

(deftest a-command-receives-only-what-it-does-not-define
  (testing "used and not defined"
    (is (str/includes? (zig/function {:line 7, :input "copy(gpa)"})
                       "const gpa = init.gpa;")))
  (testing "defined by the command"
    (is (not (str/includes? (zig/function
                             {:line 7, :input "const gpa = mine;\ncopy(gpa)"})
                            "init.gpa"))))
  (testing "a field with the same name"
    (is (not (str/includes? (zig/function {:line 7, :input "box.io"})
                            "init.io")))))

(deftest a-failure-starts-with-the-message-and-the-line-of-code
  (is (str/starts-with?
       (zig/failure "line7.zig"
                    (str "line7.zig:3:5: error: unused constant\n"
                         "    const a = 1;\n"
                         "          ^\n"
                         "more"))
       "error: unused constant\n    const a = 1;\n          ^\n\n")))

(deftest a-failed-command-does-not-show-the-code-of-zig
  (is (= "FAIL (Wrong)\nmine.zig:5:5: in test.a\n    a\n    ^\n"
         (zig/without-library
          (str "FAIL (Wrong)\n"
               "lib/std/testing.zig:93:17: in expect\n    b\n    ^\n"
               "mine.zig:5:5: in test.a\n    a\n    ^\n"
               "error: the following test command failed\n/some/test\n")))))

(deftest runs-the-commands-in-the-order-of-the-lesson
  (let [{:keys [ok error]}
        (zig/answers {:folder "generator-test"
                      :source source
                      :files  {"episode01.zig" source}}
                     [{:line 1, :input "double(21)"}
                      {:line 2, :input "double(-1)", :must-fail? true}
                      {:line 3, :input "$ zig test episode01.zig"}
                      {:line 4, :input "\"text\""}])
        [doubled refused tested text] ok]
    (is (nil? error))
    (is (= {:failed? false, :printed "42"} doubled))
    (is (:failed? refused))
    (is (str/starts-with? (:printed refused) "error: "))
    (is (str/includes? (:printed tested) "All 1 tests passed."))
    (is (= "\"text\"" (:printed text)))))

(deftest a-panic-shows-the-line-of-code
  (let [broken "const numbers = [_]u8{1};\nvar index: usize = 0;\nindex += 1;\n"
        {[{:keys [printed]}] :ok}
        (zig/answers {:folder "generator-panic"
                      :source source
                      :files  {"episode01.zig" source}}
                     [{:line       1
                       :input      (str broken "numbers[index]")
                       :must-fail? true}])]
    (is (str/starts-with? printed
                          "panic: index out of bounds: index 1, len 1\n"))
    (is (str/includes? (first (str/split printed #"\n\n"))
                       "numbers[index]"))))

(deftest finds-a-declaration
  (is (= "fn double(number: u32) u32 {\n    return number * 2;\n}"
         (str/trimr (snippet/find-zig-declaration source "double"))))
  (testing "a test"
    (is (str/includes? (snippet/find-zig-declaration source "\"doubles\"")
                       "expectEqual")))
  (testing "a name that does not exist"
    (is (nil? (snippet/find-zig-declaration source "triple")))))
