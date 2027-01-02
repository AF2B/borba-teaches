.DEFAULT_GOAL := help

HOST := 127.0.0.1
PORT := 8930
# How many compilers run at the same time.
JOBS := 6
LEAN_SOURCES := $(wildcard lean/*/*.lean)
ZIG_EXTRAS := $(wildcard zig/*/bench.zig) zig/35-lru-cache/churn.zig zig/36-threads-and-atomics/race.zig
CLOJURE_CODE := generator clojure deps.edn

.PHONY: help install build run test format check check-clojure check-lean check-zig clean

help: ## List the available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Download the libraries
	clojure -P -M:test
	cd clojure && clojure -P

build: install ## Run every example and write site/index.html
	clojure -M -m series.main

run: build ## Build the site and serve it at http://127.0.0.1:8930
	python3 -m http.server $(PORT) --bind $(HOST) -d site

test: ## Test the generator and the project of Clojure episode 28
	clojure -M:test
	cd clojure/28-namespaces-and-projects/shop && clojure -M:test

format: ## Format the Clojure and Zig code
	cljfmt fix $(CLOJURE_CODE)
	zig fmt zig generator/session.zig

check: check-clojure check-lean check-zig test build ## Everything that must pass before a commit

check-clojure: ## Formatting and lint of the Clojure episodes and the generator
	cljfmt check $(CLOJURE_CODE)
	clj-kondo --lint $(CLOJURE_CODE) --fail-level warning

check-lean: ## Warnings and unfinished proofs of the Lean episodes
	printf '%s\n' $(LEAN_SOURCES) | xargs -P $(JOBS) -I{} sh -c 'cd $$(dirname {}) && said=$$(lean -DwarningAsError=true $$(basename {})) || { echo "$$said"; exit 1; }'

check-zig: ## Formatting and lint of the Zig episodes, and the programs that no page runs
	zig fmt --check zig generator/session.zig
	cd zig && zlint --deny-warnings
	printf '%s\n' $(ZIG_EXTRAS) | xargs -P $(JOBS) -I{} zig build-exe -fno-emit-bin {}
	cd zig/45-fuzzing && zig build test broken

clean: ## Remove what was built
	rm -rf site .zig-cache .cpcache clojure/.cpcache
