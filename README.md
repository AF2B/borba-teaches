# borba-functional

Two series of 30 animated episodes, in Portuguese: Haskell from zero, and Lean 4 from zero. Every example on the page was run by the real compiler.

## Contents

- [Quick start](#quick-start)
- [What each episode has](#what-each-episode-has)
- [Structure](#structure)
- [Writing an episode](#writing-an-episode)
- [Checks](#checks)
- [Haskell episodes](#haskell-episodes)
- [Lean episodes](#lean-episodes)
- [Contact](#contact)

## Quick start

You need GHC 9.12.4 and cabal (from `ghcup`), Lean 4.37.1 (from `elan`), and `fourmolu` and `hlint` in the path.

```bash
make run
```

It builds the site and serves it at <http://127.0.0.1:8930>. Run `make` to see every target.

An episode also runs alone, from its own folder:

```bash
cd haskell/01-names-and-functions && runghc Episode01.hs
```

```bash
cd lean/01-names-and-functions && lean Episode01.lean
```

## What each episode has

- Drawings that play step by step.
- What happens under the hood.
- The ways to write each thing, with the real output below.
- Mistakes on purpose, with the message of the compiler.
- The whole source file.

## Structure

```
haskell/NN-topic/   EpisodeNN.hs and lesson.md
lean/NN-topic/      EpisodeNN.lean and lesson.md
generator/          reads the lessons, runs the examples, checks the drawings, writes the page
assets/             the page around the episodes, its style, the player and the roadmap
site/               the result, one HTML file (not in git)
```

## Writing an episode

`lesson.md` holds the text. The code never lives there: `:::code name` copies a declaration from the source file, and `:::run` sends commands to the compiler. The build stops when

- an example fails, or an example marked with `!` does not fail;
- a declaration does not exist;
- in any step of a drawing, two elements overlap, an arrow crosses an element, or something leaves the frame.

## Checks

```bash
make check
```

It runs the formatter, the linter, the compiler with warnings as errors, the tests and the build. A Lean proof with `sorry` fails, except where a lesson shows one on purpose.

## Haskell episodes

| # | Topic | Title |
|---|---|---|
| 01 | [Nomes e funções](haskell/01-names-and-functions/) | Variável é nome, não caixa |
| 02 | [Tipos](haskell/02-types/) | O tipo diz quais peças encaixam |
| 03 | [Números e operadores](haskell/03-numbers/) | Número inteiro e número com vírgula não se misturam |
| 04 | [Decisões](haskell/04-decisions/) | Decidir é escolher um valor |
| 05 | [Tuplas e listas](haskell/05-tuples-and-lists/) | Tupla junta o diferente, lista repete o igual |
| 06 | [Texto](haskell/06-text/) | Texto tem dois tipos, e cada um tem sua hora |
| 07 | [Casamento de padrões](haskell/07-pattern-matching/) | Reconhecer a forma e já pegar as partes |
| 08 | [Recursão](haskell/08-recursion/) | Repetir é resolver um problema menor |
| 09 | [Acumuladores](haskell/09-accumulators/) | Leve o resultado com você |
| 10 | [Funções que recebem funções](haskell/10-higher-order-functions/) | Função também é valor |
| 11 | [Dobras (fold)](haskell/11-folds/) | Dobrar uma lista até sobrar um valor |
| 12 | [Intervalos e compreensões](haskell/12-ranges-and-comprehensions/) | Descreva a lista que você quer |
| 13 | [Preguiça](haskell/13-laziness/) | Só o que alguém pediu é calculado |
| 14 | [Composição](haskell/14-composition/) | Ligar uma função na outra |
| 15 | [Tipos com casos](haskell/15-data-types/) | Invente o tipo que o problema pede |
| 16 | [Registros](haskell/16-records/) | Dados com nome em cada parte |
| 17 | [Tipos recursivos](haskell/17-recursive-types/) | Um tipo que contém a si mesmo |
| 18 | [Polimorfismo](haskell/18-polymorphism/) | Uma função para todos os tipos |
| 19 | [Maybe](haskell/19-maybe/) | A ausência aparece no tipo |
| 20 | [Either](haskell/20-either/) | A falha também é um valor, com motivo |
| 21 | [Newtype e construtor fechado](haskell/21-newtypes/) | Um número com significado é outro tipo |
| 22 | [Classes de tipos](haskell/22-type-classes/) | Uma habilidade que vários tipos têm |
| 23 | [Semigroup e Monoid](haskell/23-semigroups-and-monoids/) | Juntar dois e obter um do mesmo tipo |
| 24 | [Functor](haskell/24-functors/) | Mudar o conteúdo sem abrir a caixa |
| 25 | [Applicative e traverse](haskell/25-applicatives/) | Vários valores embrulhados, uma função |
| 26 | [IO](haskell/26-input-and-output/) | Falar com o mundo é montar uma receita |
| 27 | [Monad](haskell/27-monads/) | O próximo passo depende do anterior |
| 28 | [Módulos e cabal](haskell/28-modules-and-cabal/) | Dividir o programa e escolher o que mostrar |
| 29 | [Map e Set](haskell/29-maps-and-sets/) | Achar pelo nome, não pela posição |
| 30 | [Projeto final](haskell/30-final-project/) | Um programa inteiro, com tudo o que você aprendeu |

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
