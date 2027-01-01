# borba-functional

Two series of 30 animated episodes, in Portuguese: Clojure from zero, and Lean 4 from zero. Every example on the page was run for real.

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
| 01 | [Nomes e funções](clojure/01-names-and-functions/) | A ação vem primeiro |
| 02 | [Valores e tipos](clojure/02-values-and-types/) | O valor sabe o próprio tipo |
| 03 | [Números e operadores](clojure/03-numbers/) | A divisão não perde nada |
| 04 | [Decisões](clojure/04-decisions/) | Só `nil` e `false` dizem não |
| 05 | [Vetores e listas](clojure/05-vectors-and-lists/) | Vetor cresce no fim, lista cresce na frente |
| 06 | [Texto](clojure/06-text/) | Texto não muda, nasce outro |
| 07 | [Mapas](clojure/07-maps/) | O mapa é o seu tipo de dado |
| 08 | [Conjuntos](clojure/08-sets/) | Está aqui ou não está? |
| 09 | [Estruturas persistentes](clojure/09-persistent-structures/) | Nada muda, e mesmo assim é rápido |
| 10 | [Desestruturação](clojure/10-destructuring/) | Desenhe o dado e pegue as partes |
| 11 | [Funções que recebem funções](clojure/11-higher-order-functions/) | Função também é valor |
| 12 | [Recursão e loop](clojure/12-loop-and-recur/) | Repetir é resolver um problema menor |
| 13 | [Sequências](clojure/13-sequences/) | Uma interface para percorrer tudo |
| 14 | [Preguiça](clojure/14-laziness/) | Só o que alguém pediu é calculado |
| 15 | [reduce](clojure/15-reduce/) | Muitos viram um |
| 16 | [Encadear passos](clojure/16-threading-and-transducers/) | O cano entre as funções |
| 17 | [Ferramentas de coleção](clojure/17-collection-tools/) | A pergunta já tem uma função |
| 18 | [nil e ausência](clojure/18-nil-and-absence/) | A ausência tem nome: `nil` |
| 19 | [Erros](clojure/19-errors-as-data/) | A falha também é um dado, com motivo |
| 20 | [Spec](clojure/20-spec/) | Confira na entrada, confie depois |
| 21 | [Multimétodos](clojure/21-multimethods/) | Um nome, um corpo para cada caso |
| 22 | [Protocolos e records](clojure/22-protocols-and-records/) | Um contrato que vários tipos cumprem |
| 23 | [Estado com atom](clojure/23-atoms/) | O valor não muda, a referência sim |
| 24 | [Concorrência](clojure/24-concurrency/) | Várias coisas ao mesmo tempo |
| 25 | [Arquivos e efeitos](clojure/25-files-and-effects/) | O mundo fica na borda |
| 26 | [Java por dentro](clojure/26-java/) | Trinta anos de bibliotecas ao alcance |
| 27 | [Macros](clojure/27-macros/) | O código também é um dado |
| 28 | [Namespaces e projeto](clojure/28-namespaces-and-projects/) | Dividir o programa em arquivos |
| 29 | [Testes](clojure/29-tests/) | O teste é quem confere por você |
| 30 | [Projeto final](clojure/30-final-project/) | Um programa inteiro, com tudo o que você aprendeu |

## Lean episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Nomes e funções](lean/01-names-and-functions/) | Uma linguagem para programar e provar |
| 02 | [Tipos](lean/02-types/) | Tudo tem tipo, até o tipo |
| 03 | [Números](lean/03-numbers/) | Três menos cinco é zero |
| 04 | [Decisões](lean/04-decisions/) | A condição pode ser uma afirmação |
| 05 | [Pares, listas e arrays](lean/05-lists-and-arrays/) | Lista para provar, array para rodar |
| 06 | [Texto](lean/06-text/) | Texto é um bloco de bytes com regras |
| 07 | [Casamento de padrões](lean/07-pattern-matching/) | Desenhe a forma e pegue as partes |
| 08 | [Recursão e término](lean/08-recursion/) | Toda recursão precisa ter fim |
| 09 | [Funções de ordem superior](lean/09-higher-order-functions/) | A função que recebe a regra |
| 10 | [Estruturas](lean/10-structures/) | Dados com nome e com garantia |
| 11 | [Tipos indutivos](lean/11-inductive-types/) | Diga todas as formas possíveis |
| 12 | [Option e Except](lean/12-option-and-except/) | A falha também é um valor |
| 13 | [Polimorfismo](lean/13-polymorphism/) | O tipo é mais um argumento |
| 14 | [Classes de tipos](lean/14-type-classes/) | Um contrato que Lean preenche sozinho |
| 15 | [Functor, Monad e do](lean/15-monads-and-do/) | O `do` que parece imperativo |
| 16 | [IO e programas](lean/16-programs/) | Da regra ao programa que roda |
| 17 | [Proposições são tipos](lean/17-propositions-as-types/) | A afirmação é o tipo, a prova é o valor |
| 18 | [As primeiras provas](lean/18-first-proofs/) | Conversar com o objetivo |
| 19 | [Implicação e para todo](lean/19-implication-and-forall/) | Suponha, use, conclua |
| 20 | [E, ou, não](lean/20-and-or-not/) | Montar e desmontar afirmações |
| 21 | [Igualdade](lean/21-equality/) | Trocar iguais por iguais |
| 22 | [simp](lean/22-simp/) | Simplificar até sobrar o óbvio |
| 23 | [Existe](lean/23-exists/) | Mostrar que existe é mostrar qual |
| 24 | [Indução](lean/24-induction/) | Um dominó prova infinitos casos |
| 25 | [Indução em listas](lean/25-induction-on-lists/) | Provar sobre listas de qualquer tamanho |
| 26 | [Aritmética automática](lean/26-arithmetic/) | Deixe a conta com a máquina |
| 27 | [Tipos dependentes](lean/27-dependent-types/) | O tipo que conhece o valor |
| 28 | [Provar um programa](lean/28-verified-queue/) | O programa e a prova de que ele está certo |
| 29 | [Confiança e limites](lean/29-trust-and-limits/) | Em que você confia quando Lean aceita |
| 30 | [Projeto final](lean/30-final-project/) | Ordenar, com garantia de ponta a ponta |

## Contact

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
