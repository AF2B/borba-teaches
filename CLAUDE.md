# borba-teaches

Animated series in English, with a full Portuguese version. Read `README.md` for the format of a lesson.

- **Languages**: only Zig, Lean and Clojure. No other language gets an episode, a roadmap stage or a comparison. What a language stands on may be named: the JVM for Clojure, C for Zig.
- **Order**: always Zig, then Lean, then Clojure. Zig is the main focus of the home page.
- **Footer**: every page shows GitHub (`github.com/AF2B`), GitLab (`gitlab.com/andre.borbaaf2b`), Codeberg (`codeberg.org/Borba`) and Gmail. Both READMEs show the same four. A test checks the footer.
- **Roadmap**: `assets/en/roadmap.edn` and `assets/pt-BR/roadmap.edn`. A new episode needs a stage in both, or the tests fail.
- **Human languages**: the site opens in simple English, at `/`. Simple Portuguese is at `/pt-BR/`, and the button in the header keeps the reader on the same lesson. Every text exists in both: `lesson.txt` and `lesson.pt-BR.txt`, `assets/en/` and `assets/pt-BR/`, `README.md` and `docs/pt-BR/README.md`. A change in one goes to the other. Code, program output and commits are in English only.
- **Before a commit**: `make check`.
