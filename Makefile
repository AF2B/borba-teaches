.DEFAULT_GOAL := help

HOST := 127.0.0.1
PORT := 8930
# How many compilers run at the same time.
JOBS := 6
HASKELL_SOURCES := $(wildcard haskell/*/*.hs haskell/*/*/*.hs)
EPISODES := $(wildcard haskell/*/*.hs)
LEAN_SOURCES := $(wildcard lean/*/*.lean)
# The episodes have no cabal file, so the tools need to be told the language.
FOURMOLU := fourmolu -q --ghc-opt -XGHC2021
GENERATOR := generator/src generator/app generator/test

.PHONY: help install build run test format check check-haskell check-lean clean

help: ## List the available targets
	@awk 'BEGIN {FS = ":.*## "} /^[a-z-]+:.*## / {printf "  %-15s %s\n", $$1, $$2}' $(MAKEFILE_LIST)

install: ## Compile the generator and its libraries
	cabal build all

build: ## Run every example and write site/index.html
	cabal run -v1 exe:series

run: build ## Build the site and serve it at http://127.0.0.1:8930
	python3 -m http.server $(PORT) --bind $(HOST) -d site

test: ## Test the generator
	cabal test all --test-show-details=direct

format: ## Format the Haskell code
	$(FOURMOLU) -i $(GENERATOR) $(HASKELL_SOURCES)

check: check-haskell check-lean test build ## Everything that must pass before a commit

check-haskell: ## Formatting, lint and warnings of the Haskell episodes and the generator
	$(FOURMOLU) --mode check $(GENERATOR) $(HASKELL_SOURCES)
	hlint $(GENERATOR)
	hlint -XGHC2021 $(HASKELL_SOURCES)
	printf '%s\n' $(EPISODES) | xargs -P $(JOBS) -I{} sh -c 'ghc -v0 -Wall -Werror -fno-code -i$$(dirname {}) {}'

check-lean: ## Warnings and unfinished proofs of the Lean episodes
	printf '%s\n' $(LEAN_SOURCES) | xargs -P $(JOBS) -I{} sh -c 'cd $$(dirname {}) && said=$$(lean -DwarningAsError=true $$(basename {})) || { echo "$$said"; exit 1; }'

clean: ## Remove what was built
	cabal clean
	rm -rf site
