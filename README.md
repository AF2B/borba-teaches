# borba-teaches

Zig, Lean 4 and Clojure from zero: three series, 109 animated episodes. Every example was run for real.

[![Site](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml/badge.svg?branch=main)](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml)
[![Zig 0.17.1](https://img.shields.io/badge/Zig-0.17.1-0074D9?logo=zig&logoColor=white)](https://ziglang.org)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-0074D9)](https://lean-lang.org)
[![Clojure 1.12.6](https://img.shields.io/badge/Clojure-1.12.6-0074D9?logo=clojure&logoColor=white)](https://clojure.org)
[![Java 25](https://img.shields.io/badge/Java-25-0074D9?logo=openjdk&logoColor=white)](https://openjdk.org/projects/jdk/25/)
[![109 episodes](https://img.shields.io/badge/episodes-109-0074D9)](#zig-episodes)
[![English and Portuguese](https://img.shields.io/badge/lessons-en%20%7C%20pt--BR-0074D9)](https://af2b.github.io/borba-teaches/pt-BR/)

**English** | [Português (Brasil)](docs/pt-BR/README.md)

> [!IMPORTANT]
> **To learn, open the site: <https://af2b.github.io/borba-teaches/>**
>
> The folders `zig/`, `lean/` and `clojure/` hold what the site is made from. A `lesson.txt` is written for the generator: on the site it is an animated page.

The site is in English. The button in its header changes to Portuguese and stays on the same lesson. The Portuguese site starts at <https://af2b.github.io/borba-teaches/pt-BR/>.

## Contents

- [Quick start](#quick-start)
- [What each episode has](#what-each-episode-has)
- [Structure](#structure)
- [Writing an episode](#writing-an-episode)
- [Checks](#checks)
- [Zig episodes](#zig-episodes)
- [Lean episodes](#lean-episodes)
- [Clojure episodes](#clojure-episodes)
- [Contact](#contact)

## Quick start

You need Zig 0.17.1, Lean 4.37.1 (from `elan`), and the Clojure CLI with Java 25. `make check` also needs `cljfmt`, `clj-kondo` and `zlint` in the path. The library versions are fixed in each `deps.edn`.

```bash
make run
```

It builds the site and serves it at <http://127.0.0.1:8930>. The first build takes a few minutes, because Zig compiles its own library. Run `make` to see every target.

An episode also runs alone:

```bash
cd clojure && clojure -M -m episode01
```

```bash
cd lean/01-names-and-functions && lean Episode01.lean
```

```bash
cd zig/01-names-and-functions && zig run episode01.zig
```

## What each episode has

- Drawings that play step by step.
- What happens under the hood.
- The ways to write each thing, with the real output below.
- Mistakes on purpose, with the real message.
- The whole source file.

## Structure

```
zig/NN-topic/       episodeNN.zig, the lesson in both languages and a link to the page
lean/NN-topic/      EpisodeNN.lean, the lesson in both languages and a link to the page
clojure/NN-topic/   episodeNN.clj, the lesson in both languages and a link to the page
generator/          reads the lessons, runs the examples, checks the drawings, writes the pages
assets/             the page around the episodes, its style and the player
assets/en/          the home page, the roadmaps and the texts of the interface
assets/pt-BR/       the same files in Portuguese
docs/pt-BR/         this page in Portuguese
site/               the result, one HTML file for each language (not in git)
```

## Writing an episode

`lesson.txt` is the source of a page, not the page: the animated version is on the site. `make build` also writes the `README.md` of each episode folder from it. It is Markdown plus blocks that start with `:::`, a notation of this repository that only `generator/` reads. `:::scene` describes a drawing, step by step.

`lesson.txt` is the original, in English. `lesson.pt-BR.txt` is the same lesson in Portuguese: only the texts change. The commands, the blocks and the steps of each drawing stay the same, because both pages show the same run.

A new episode also needs a stage in `assets/en/roadmap.edn` and in `assets/pt-BR/roadmap.edn`, which says what to learn in each language, in which episodes, and when to move on.

The code never lives in the lesson: `:::code name` copies a declaration from the source file, and `:::run` sends commands to a real session of the language. Zig has no session, so the commands become a program. The build stops when

- an example fails, or an example marked with `!` does not fail;
- a declaration does not exist;
- a lesson has no translation, or the translation left the original;
- in any step of a drawing, two elements overlap, an arrow crosses an element, or something leaves the frame.

## Checks

```bash
make check
```

It runs the formatters, the linters, the tests, the Lean compiler with warnings as errors, and the build. A Clojure episode that makes the compiler warn about reflection stops the build. A Lean proof with `sorry` fails, except where a lesson shows one on purpose.

Each push to `main` runs the tests and the build on GitHub Actions and updates the site.

## Zig episodes

The first 30 cover the language. From 31 on, four blocks go deeper, and each one ends with a project.

### The language

| # | Topic | Title |
|---|---|---|
| 01 | [Names and functions](https://af2b.github.io/borba-teaches/#zig-01) | A small program with no secrets |
| 02 | [Values and types](https://af2b.github.io/borba-teaches/#zig-02) | The type is settled before running |
| 03 | [Integers](https://af2b.github.io/borba-teaches/#zig-03) | What happens when it does not fit |
| 04 | [Conversions and floats](https://af2b.github.io/borba-teaches/#zig-04) | Converting is a decision you write down |
| 05 | [Decisions](https://af2b.github.io/borba-teaches/#zig-05) | Choose and answer |
| 06 | [Loops](https://af2b.github.io/borba-teaches/#zig-06) | Repeat, and know when to stop |
| 07 | [Arrays](https://af2b.github.io/borba-teaches/#zig-07) | Boxes side by side |
| 08 | [Pointers](https://af2b.github.io/borba-teaches/#zig-08) | The address of a value |
| 09 | [Slices](https://af2b.github.io/borba-teaches/#zig-09) | A window into memory |
| 10 | [Text](https://af2b.github.io/borba-teaches/#zig-10) | Text is a row of bytes |
| 11 | [Structs](https://af2b.github.io/borba-teaches/#zig-11) | Many values, one name |
| 12 | [Enums](https://af2b.github.io/borba-teaches/#zig-12) | A closed list of possibilities |
| 13 | [Tagged unions](https://af2b.github.io/borba-teaches/#zig-13) | One value with many shapes |
| 14 | [Optionals](https://af2b.github.io/borba-teaches/#zig-14) | There may be nothing there |
| 15 | [Errors](https://af2b.github.io/borba-teaches/#zig-15) | Failing is part of the answer |
| 16 | [defer and errdefer](https://af2b.github.io/borba-teaches/#zig-16) | Clean up in the right place |
| 17 | [Stack and heap](https://af2b.github.io/borba-teaches/#zig-17) | Who keeps it and who gives it back |
| 18 | [Allocators](https://af2b.github.io/borba-teaches/#zig-18) | The caller decides where it comes from |
| 19 | [ArrayList](https://af2b.github.io/borba-teaches/#zig-19) | An array that grows |
| 20 | [Hash maps](https://af2b.github.io/borba-teaches/#zig-20) | Find it by the key |
| 21 | [Printing and reading](https://af2b.github.io/borba-teaches/#zig-21) | Write without knowing where |
| 22 | [Files and arguments](https://af2b.github.io/borba-teaches/#zig-22) | Talk to the rest of the computer |
| 23 | [comptime](https://af2b.github.io/borba-teaches/#zig-23) | Run before running |
| 24 | [Generics](https://af2b.github.io/borba-teaches/#zig-24) | A type as an argument |
| 25 | [Functions as values](https://af2b.github.io/borba-teaches/#zig-25) | Hand over what to do |
| 26 | [Bytes and C](https://af2b.github.io/borba-teaches/#zig-26) | The place of each byte |
| 27 | [Concurrency](https://af2b.github.io/borba-teaches/#zig-27) | Do not stand there waiting |
| 28 | [Tests](https://af2b.github.io/borba-teaches/#zig-28) | One program that checks another |
| 29 | [Modules and build](https://af2b.github.io/borba-teaches/#zig-29) | More than one file |
| 30 | [Final project](https://af2b.github.io/borba-teaches/#zig-30) | A real report |

### Data structures

| # | Topic | Title |
|---|---|---|
| 31 | [Ring buffer](https://af2b.github.io/borba-teaches/#zig-31) | A queue that goes around |
| 32 | [Hash table inside](https://af2b.github.io/borba-teaches/#zig-32) | From the key to the place |
| 33 | [Heap](https://af2b.github.io/borba-teaches/#zig-33) | The smallest always on top |
| 34 | [Search tree](https://af2b.github.io/borba-teaches/#zig-34) | Smaller to the left, larger to the right |
| 35 | [Linked list and LRU cache](https://af2b.github.io/borba-teaches/#zig-35) | Out goes what nobody looks for |

### Concurrency and networking

| # | Topic | Title |
|---|---|---|
| 36 | [Threads and atomics](https://af2b.github.io/borba-teaches/#zig-36) | Many cores, one memory |
| 37 | [Waiting in line](https://af2b.github.io/borba-teaches/#zig-37) | Sleep until called |
| 38 | [Cancellation and deadlines](https://af2b.github.io/borba-teaches/#zig-38) | Know when to give up |
| 39 | [TCP](https://af2b.github.io/borba-teaches/#zig-39) | A pipe, not a mailbox |
| 40 | [HTTP server](https://af2b.github.io/borba-teaches/#zig-40) | Serve everyone |

### Performance

| # | Topic | Title |
|---|---|---|
| 41 | [Measuring](https://af2b.github.io/borba-teaches/#zig-41) | The stopwatch lies too |
| 42 | [Processor cache](https://af2b.github.io/borba-teaches/#zig-42) | The neighbor already came along |
| 43 | [SIMD](https://af2b.github.io/borba-teaches/#zig-43) | Thirty-two at a time |
| 44 | [A fast reader](https://af2b.github.io/borba-teaches/#zig-44) | Faster, with the same answer |

### Reliability

| # | Topic | Title |
|---|---|---|
| 45 | [Fuzzing](https://af2b.github.io/borba-teaches/#zig-45) | The entry nobody imagined |
| 46 | [Injected failures](https://af2b.github.io/borba-teaches/#zig-46) | Break it before it breaks |
| 47 | [Binary format](https://af2b.github.io/borba-teaches/#zig-47) | Each byte in its place |
| 48 | [Writing without losing](https://af2b.github.io/borba-teaches/#zig-48) | What if the power ends now? |
| 49 | [Key-value store](https://af2b.github.io/borba-teaches/#zig-49) | A real database |

## Lean episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Names and functions](https://af2b.github.io/borba-teaches/#lean-01) | One language to program and to prove |
| 02 | [Types](https://af2b.github.io/borba-teaches/#lean-02) | Everything has a type, even the type |
| 03 | [Numbers](https://af2b.github.io/borba-teaches/#lean-03) | Three minus five is zero |
| 04 | [Decisions](https://af2b.github.io/borba-teaches/#lean-04) | A condition can be a statement |
| 05 | [Pairs, lists and arrays](https://af2b.github.io/borba-teaches/#lean-05) | Lists to prove, arrays to run |
| 06 | [Text](https://af2b.github.io/borba-teaches/#lean-06) | Text is a block of bytes with rules |
| 07 | [Pattern matching](https://af2b.github.io/borba-teaches/#lean-07) | Draw the shape and take the parts |
| 08 | [Recursion and termination](https://af2b.github.io/borba-teaches/#lean-08) | Every recursion must end |
| 09 | [Higher-order functions](https://af2b.github.io/borba-teaches/#lean-09) | The function that receives the rule |
| 10 | [Structures](https://af2b.github.io/borba-teaches/#lean-10) | Data with a name and a guarantee |
| 11 | [Inductive types](https://af2b.github.io/borba-teaches/#lean-11) | Say every possible form |
| 12 | [Option and Except](https://af2b.github.io/borba-teaches/#lean-12) | Failure is a value too |
| 13 | [Polymorphism](https://af2b.github.io/borba-teaches/#lean-13) | The type is one more argument |
| 14 | [Type classes](https://af2b.github.io/borba-teaches/#lean-14) | A contract that Lean fills in by itself |
| 15 | [Functor, Monad and do](https://af2b.github.io/borba-teaches/#lean-15) | The `do` that looks imperative |
| 16 | [IO and programs](https://af2b.github.io/borba-teaches/#lean-16) | From the rule to a program that runs |
| 17 | [Propositions are types](https://af2b.github.io/borba-teaches/#lean-17) | The statement is the type, the proof is the value |
| 18 | [First proofs](https://af2b.github.io/borba-teaches/#lean-18) | Talking to the goal |
| 19 | [Implication and for all](https://af2b.github.io/borba-teaches/#lean-19) | Assume, use, conclude |
| 20 | [And, or, not](https://af2b.github.io/borba-teaches/#lean-20) | Build statements and take them apart |
| 21 | [Equality](https://af2b.github.io/borba-teaches/#lean-21) | Replace equals with equals |
| 22 | [simp](https://af2b.github.io/borba-teaches/#lean-22) | Simplify until only the obvious is left |
| 23 | [Exists](https://af2b.github.io/borba-teaches/#lean-23) | To show that it exists is to show which one |
| 24 | [Induction](https://af2b.github.io/borba-teaches/#lean-24) | One domino proves infinitely many cases |
| 25 | [Induction on lists](https://af2b.github.io/borba-teaches/#lean-25) | Proofs about lists of any size |
| 26 | [Automatic arithmetic](https://af2b.github.io/borba-teaches/#lean-26) | Leave the sums to the machine |
| 27 | [Dependent types](https://af2b.github.io/borba-teaches/#lean-27) | The type that knows the value |
| 28 | [Proving a program](https://af2b.github.io/borba-teaches/#lean-28) | The program and the proof that it is right |
| 29 | [Trust and limits](https://af2b.github.io/borba-teaches/#lean-29) | What you trust when Lean accepts |
| 30 | [Final project](https://af2b.github.io/borba-teaches/#lean-30) | Sorting, guaranteed from end to end |

## Clojure episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Names and functions](https://af2b.github.io/borba-teaches/#clojure-01) | The action comes first |
| 02 | [Values and types](https://af2b.github.io/borba-teaches/#clojure-02) | A value knows its own type |
| 03 | [Numbers and operators](https://af2b.github.io/borba-teaches/#clojure-03) | Division loses nothing |
| 04 | [Decisions](https://af2b.github.io/borba-teaches/#clojure-04) | Only `nil` and `false` say no |
| 05 | [Vectors and lists](https://af2b.github.io/borba-teaches/#clojure-05) | A vector grows at the end, a list at the front |
| 06 | [Text](https://af2b.github.io/borba-teaches/#clojure-06) | Text never changes, a new one is born |
| 07 | [Maps](https://af2b.github.io/borba-teaches/#clojure-07) | The map is your data type |
| 08 | [Sets](https://af2b.github.io/borba-teaches/#clojure-08) | Is it here or not? |
| 09 | [Persistent structures](https://af2b.github.io/borba-teaches/#clojure-09) | Nothing changes, and it is still fast |
| 10 | [Destructuring](https://af2b.github.io/borba-teaches/#clojure-10) | Draw the data and take the parts |
| 11 | [Functions that take functions](https://af2b.github.io/borba-teaches/#clojure-11) | A function is a value too |
| 12 | [Recursion and loop](https://af2b.github.io/borba-teaches/#clojure-12) | Repeating is solving a smaller problem |
| 13 | [Sequences](https://af2b.github.io/borba-teaches/#clojure-13) | One interface to walk through everything |
| 14 | [Laziness](https://af2b.github.io/borba-teaches/#clojure-14) | Only what someone asked for is computed |
| 15 | [reduce](https://af2b.github.io/borba-teaches/#clojure-15) | Many become one |
| 16 | [Connecting steps](https://af2b.github.io/borba-teaches/#clojure-16) | The pipe between functions |
| 17 | [Collection tools](https://af2b.github.io/borba-teaches/#clojure-17) | The question already has a function |
| 18 | [nil and absence](https://af2b.github.io/borba-teaches/#clojure-18) | Absence has a name: `nil` |
| 19 | [Errors](https://af2b.github.io/borba-teaches/#clojure-19) | Failure is data too, with a reason |
| 20 | [Spec](https://af2b.github.io/borba-teaches/#clojure-20) | Check at the door, trust afterwards |
| 21 | [Multimethods](https://af2b.github.io/borba-teaches/#clojure-21) | One name, one body for each case |
| 22 | [Protocols and records](https://af2b.github.io/borba-teaches/#clojure-22) | A contract that many types fulfill |
| 23 | [State with atom](https://af2b.github.io/borba-teaches/#clojure-23) | The value does not change, the reference does |
| 24 | [Concurrency](https://af2b.github.io/borba-teaches/#clojure-24) | Many things at the same time |
| 25 | [Files and effects](https://af2b.github.io/borba-teaches/#clojure-25) | The world stays at the edge |
| 26 | [Java under the hood](https://af2b.github.io/borba-teaches/#clojure-26) | Thirty years of libraries within reach |
| 27 | [Macros](https://af2b.github.io/borba-teaches/#clojure-27) | Code is data too |
| 28 | [Namespaces and projects](https://af2b.github.io/borba-teaches/#clojure-28) | Split the program into files |
| 29 | [Tests](https://af2b.github.io/borba-teaches/#clojure-29) | The test checks it for you |
| 30 | [Final project](https://af2b.github.io/borba-teaches/#clojure-30) | A whole program, with everything you learned |

## Contact

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [Codeberg](https://codeberg.org/Borba) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
