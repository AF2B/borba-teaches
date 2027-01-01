# borba-teaches

Clojure from zero and Lean 4 from zero: two series of 30 animated episodes. Every example was run for real.

[![Clojure 1.12.6](https://img.shields.io/badge/Clojure-1.12.6-0074D9?logo=clojure&logoColor=white)](https://clojure.org)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-0074D9)](https://lean-lang.org)
[![Java 25](https://img.shields.io/badge/Java-25-0074D9?logo=openjdk&logoColor=white)](https://openjdk.org/projects/jdk/25/)
[![60 episodes](https://img.shields.io/badge/episodes-60-0074D9)](#clojure-episodes)
[![Lessons in Portuguese](https://img.shields.io/badge/lessons-pt--BR-0074D9)](docs/pt-BR/README.md)

**English** | [Português (Brasil)](docs/pt-BR/README.md)

The lessons and the site are in Portuguese. The code and its documentation are in English.

## Contents

- [Quick start](#quick-start)
- [What each episode has](#what-each-episode-has)
- [Structure](#structure)
- [Writing an episode](#writing-an-episode)
- [Checks](#checks)
- [Clojure episodes](#clojure-episodes)
- [Lean episodes](#lean-episodes)
- [Contact](#contact)

## Quick start

You need Java 25, the Clojure CLI, Lean 4.37.1 (from `elan`), and `cljfmt` and `clj-kondo` in the path. The library versions are fixed in each `deps.edn`.

```bash
make run
```

It builds the site and serves it at <http://127.0.0.1:8930>. Run `make` to see every target.

An episode also runs alone:

```bash
cd clojure && clojure -M -m episode01
```

```bash
cd lean/01-names-and-functions && lean Episode01.lean
```

## What each episode has

- Drawings that play step by step.
- What happens under the hood.
- The ways to write each thing, with the real output below.
- Mistakes on purpose, with the real message.
- The whole source file.

## Structure

```
clojure/NN-topic/   episodeNN.clj and lesson.md
lean/NN-topic/      EpisodeNN.lean and lesson.md
generator/          reads the lessons, runs the examples, checks the drawings, writes the page
assets/             the page around the episodes, its style, the player and the roadmap
docs/pt-BR/         this page in Portuguese
site/               the result, one HTML file (not in git)
```

## Writing an episode

`lesson.md` holds the text. The code never lives there: `:::code name` copies a declaration from the source file, and `:::run` sends commands to a real session of the language. The build stops when

- an example fails, or an example marked with `!` does not fail;
- a declaration does not exist;
- in any step of a drawing, two elements overlap, an arrow crosses an element, or something leaves the frame.

## Checks

```bash
make check
```

It runs the formatter, the linter, the tests, the Lean compiler with warnings as errors, and the build. A Clojure episode that makes the compiler warn about reflection stops the build. A Lean proof with `sorry` fails, except where a lesson shows one on purpose.

## Clojure episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Names and functions](clojure/01-names-and-functions/) | The action comes first |
| 02 | [Values and types](clojure/02-values-and-types/) | A value knows its own type |
| 03 | [Numbers and operators](clojure/03-numbers/) | Division loses nothing |
| 04 | [Decisions](clojure/04-decisions/) | Only `nil` and `false` say no |
| 05 | [Vectors and lists](clojure/05-vectors-and-lists/) | A vector grows at the end, a list at the front |
| 06 | [Text](clojure/06-text/) | Text never changes, a new one is born |
| 07 | [Maps](clojure/07-maps/) | The map is your data type |
| 08 | [Sets](clojure/08-sets/) | Is it here or not? |
| 09 | [Persistent structures](clojure/09-persistent-structures/) | Nothing changes, and it is still fast |
| 10 | [Destructuring](clojure/10-destructuring/) | Draw the data and take the parts |
| 11 | [Functions that take functions](clojure/11-higher-order-functions/) | A function is a value too |
| 12 | [Recursion and loop](clojure/12-loop-and-recur/) | Repeating is solving a smaller problem |
| 13 | [Sequences](clojure/13-sequences/) | One interface to walk through everything |
| 14 | [Laziness](clojure/14-laziness/) | Only what someone asked for is computed |
| 15 | [reduce](clojure/15-reduce/) | Many become one |
| 16 | [Connecting steps](clojure/16-threading-and-transducers/) | The pipe between functions |
| 17 | [Collection tools](clojure/17-collection-tools/) | The question already has a function |
| 18 | [nil and absence](clojure/18-nil-and-absence/) | Absence has a name: `nil` |
| 19 | [Errors](clojure/19-errors-as-data/) | Failure is data too, with a reason |
| 20 | [Spec](clojure/20-spec/) | Check at the door, trust afterwards |
| 21 | [Multimethods](clojure/21-multimethods/) | One name, one body for each case |
| 22 | [Protocols and records](clojure/22-protocols-and-records/) | A contract that many types fulfil |
| 23 | [State with atom](clojure/23-atoms/) | The value does not change, the reference does |
| 24 | [Concurrency](clojure/24-concurrency/) | Many things at the same time |
| 25 | [Files and effects](clojure/25-files-and-effects/) | The world stays at the edge |
| 26 | [Java under the hood](clojure/26-java/) | Thirty years of libraries within reach |
| 27 | [Macros](clojure/27-macros/) | Code is data too |
| 28 | [Namespaces and projects](clojure/28-namespaces-and-projects/) | Split the program into files |
| 29 | [Tests](clojure/29-tests/) | The test checks it for you |
| 30 | [Final project](clojure/30-final-project/) | A whole program, with everything you learned |

## Lean episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Names and functions](lean/01-names-and-functions/) | One language to program and to prove |
| 02 | [Types](lean/02-types/) | Everything has a type, even the type |
| 03 | [Numbers](lean/03-numbers/) | Three minus five is zero |
| 04 | [Decisions](lean/04-decisions/) | A condition can be a statement |
| 05 | [Pairs, lists and arrays](lean/05-lists-and-arrays/) | Lists to prove, arrays to run |
| 06 | [Text](lean/06-text/) | Text is a block of bytes with rules |
| 07 | [Pattern matching](lean/07-pattern-matching/) | Draw the shape and take the parts |
| 08 | [Recursion and termination](lean/08-recursion/) | Every recursion must end |
| 09 | [Higher-order functions](lean/09-higher-order-functions/) | The function that receives the rule |
| 10 | [Structures](lean/10-structures/) | Data with a name and a guarantee |
| 11 | [Inductive types](lean/11-inductive-types/) | Say every possible form |
| 12 | [Option and Except](lean/12-option-and-except/) | Failure is a value too |
| 13 | [Polymorphism](lean/13-polymorphism/) | The type is one more argument |
| 14 | [Type classes](lean/14-type-classes/) | A contract that Lean fills in by itself |
| 15 | [Functor, Monad and do](lean/15-monads-and-do/) | The `do` that looks imperative |
| 16 | [IO and programs](lean/16-programs/) | From the rule to a program that runs |
| 17 | [Propositions are types](lean/17-propositions-as-types/) | The statement is the type, the proof is the value |
| 18 | [First proofs](lean/18-first-proofs/) | Talking to the goal |
| 19 | [Implication and for all](lean/19-implication-and-forall/) | Assume, use, conclude |
| 20 | [And, or, not](lean/20-and-or-not/) | Build statements and take them apart |
| 21 | [Equality](lean/21-equality/) | Replace equals with equals |
| 22 | [simp](lean/22-simp/) | Simplify until only the obvious is left |
| 23 | [Exists](lean/23-exists/) | To show that it exists is to show which one |
| 24 | [Induction](lean/24-induction/) | One domino proves infinitely many cases |
| 25 | [Induction on lists](lean/25-induction-on-lists/) | Proofs about lists of any size |
| 26 | [Automatic arithmetic](lean/26-arithmetic/) | Leave the sums to the machine |
| 27 | [Dependent types](lean/27-dependent-types/) | The type that knows the value |
| 28 | [Proving a program](lean/28-verified-queue/) | The program and the proof that it is right |
| 29 | [Trust and limits](lean/29-trust-and-limits/) | What you trust when Lean accepts |
| 30 | [Final project](lean/30-final-project/) | Sorting, guaranteed from end to end |

## Contact

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
