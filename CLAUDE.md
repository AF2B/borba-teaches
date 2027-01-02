# borba-teaches

Animated series in Portuguese. Read `README.md` for the format of a lesson.

- **Languages**: only Zig, Lean and Clojure. No other language gets an episode, a roadmap stage or a comparison. What a language stands on may be named: the JVM for Clojure, C for Zig.
- **Order**: always Zig, then Lean, then Clojure. Zig is the main focus of the home page.
- **Footer**: every page shows GitHub (`github.com/AF2B`), GitLab (`gitlab.com/andre.borbaaf2b`), Codeberg (`codeberg.org/Borba`) and Gmail. Both READMEs show the same four. A test checks the footer.
- **Roadmap**: `assets/roadmap.edn`. A new episode needs a stage there, or the tests fail.
- **Text**: the site is in simple Portuguese; code, commits and the main README are in English. A change in one README goes to the other.
- **Before a commit**: `make check`.
