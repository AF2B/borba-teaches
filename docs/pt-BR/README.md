# borba-teaches

Clojure do zero e Lean 4 do zero: duas séries de 30 episódios animados. Todo exemplo foi executado de verdade.

[![Clojure 1.12.6](https://img.shields.io/badge/Clojure-1.12.6-0074D9?logo=clojure&logoColor=white)](https://clojure.org)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-0074D9)](https://lean-lang.org)
[![Java 25](https://img.shields.io/badge/Java-25-0074D9?logo=openjdk&logoColor=white)](https://openjdk.org/projects/jdk/25/)
[![60 episódios](https://img.shields.io/badge/epis%C3%B3dios-60-0074D9)](#episódios-de-clojure)
[![Lições em português](https://img.shields.io/badge/li%C3%A7%C3%B5es-pt--BR-0074D9)](#o-que-cada-episódio-tem)

[English](../../README.md) | **Português (Brasil)**

As lições e o site são em português. O código e a documentação dele são em inglês.

## Índice

- [Início rápido](#início-rápido)
- [O que cada episódio tem](#o-que-cada-episódio-tem)
- [Estrutura](#estrutura)
- [Como escrever um episódio](#como-escrever-um-episódio)
- [Conferências](#conferências)
- [Episódios de Clojure](#episódios-de-clojure)
- [Episódios de Lean](#episódios-de-lean)
- [Contato](#contato)

## Início rápido

Você precisa de Java 25, da CLI do Clojure, de Lean 4.37.1 (pelo `elan`) e de `cljfmt` e `clj-kondo` no PATH. As versões das bibliotecas estão fixadas em cada `deps.edn`. Rode os comandos na raiz do repositório.

```bash
make run
```

Monta o site e serve em <http://127.0.0.1:8930>. Rode `make` para ver todos os alvos.

Um episódio também roda sozinho:

```bash
cd clojure && clojure -M -m episode01
```

```bash
cd lean/01-names-and-functions && lean Episode01.lean
```

## O que cada episódio tem

- Desenhos que avançam passo a passo.
- O que acontece por baixo dos panos.
- As formas de escrever cada coisa, com a saída real embaixo.
- Erros de propósito, com a mensagem real.
- O arquivo inteiro do código.

## Estrutura

```
clojure/NN-assunto/   episodeNN.clj e lesson.md
lean/NN-assunto/      EpisodeNN.lean e lesson.md
generator/            lê as lições, roda os exemplos, confere os desenhos, escreve a página
assets/               a página em volta dos episódios, o estilo, o player e o roadmap
docs/pt-BR/           esta página
site/                 o resultado, um arquivo HTML (fora do git)
```

## Como escrever um episódio

O texto fica no `lesson.md`. O código nunca mora ali: `:::code nome` copia uma declaração do arquivo de código, e `:::run` envia comandos para uma sessão real da linguagem. A montagem é interrompida quando

- um exemplo falha, ou um exemplo marcado com `!` não falha;
- uma declaração não existe;
- em qualquer passo de um desenho, dois elementos se sobrepõem, uma seta cruza um elemento ou algo sai do quadro.

## Conferências

```bash
make check
```

Roda o formatador, o lint, os testes, o compilador de Lean com avisos como erro e a montagem do site. Um episódio de Clojure que gera aviso de reflexão interrompe a montagem. Uma prova de Lean com `sorry` falha, exceto onde a lição mostra uma de propósito.

## Episódios de Clojure

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](../../clojure/01-names-and-functions/) | A ação vem primeiro |
| 02 | [Valores e tipos](../../clojure/02-values-and-types/) | O valor sabe o próprio tipo |
| 03 | [Números e operadores](../../clojure/03-numbers/) | A divisão não perde nada |
| 04 | [Decisões](../../clojure/04-decisions/) | Só `nil` e `false` dizem não |
| 05 | [Vetores e listas](../../clojure/05-vectors-and-lists/) | Vetor cresce no fim, lista cresce na frente |
| 06 | [Texto](../../clojure/06-text/) | Texto não muda, nasce outro |
| 07 | [Mapas](../../clojure/07-maps/) | O mapa é o seu tipo de dado |
| 08 | [Conjuntos](../../clojure/08-sets/) | Está aqui ou não está? |
| 09 | [Estruturas persistentes](../../clojure/09-persistent-structures/) | Nada muda, e mesmo assim é rápido |
| 10 | [Desestruturação](../../clojure/10-destructuring/) | Desenhe o dado e pegue as partes |
| 11 | [Funções que recebem funções](../../clojure/11-higher-order-functions/) | Função também é valor |
| 12 | [Recursão e loop](../../clojure/12-loop-and-recur/) | Repetir é resolver um problema menor |
| 13 | [Sequências](../../clojure/13-sequences/) | Uma interface para percorrer tudo |
| 14 | [Preguiça](../../clojure/14-laziness/) | Só o que alguém pediu é calculado |
| 15 | [reduce](../../clojure/15-reduce/) | Muitos viram um |
| 16 | [Encadear passos](../../clojure/16-threading-and-transducers/) | O cano entre as funções |
| 17 | [Ferramentas de coleção](../../clojure/17-collection-tools/) | A pergunta já tem uma função |
| 18 | [nil e ausência](../../clojure/18-nil-and-absence/) | A ausência tem nome: `nil` |
| 19 | [Erros](../../clojure/19-errors-as-data/) | A falha também é um dado, com motivo |
| 20 | [Spec](../../clojure/20-spec/) | Confira na entrada, confie depois |
| 21 | [Multimétodos](../../clojure/21-multimethods/) | Um nome, um corpo para cada caso |
| 22 | [Protocolos e records](../../clojure/22-protocols-and-records/) | Um contrato que vários tipos cumprem |
| 23 | [Estado com atom](../../clojure/23-atoms/) | O valor não muda, a referência sim |
| 24 | [Concorrência](../../clojure/24-concurrency/) | Várias coisas ao mesmo tempo |
| 25 | [Arquivos e efeitos](../../clojure/25-files-and-effects/) | O mundo fica na borda |
| 26 | [Java por dentro](../../clojure/26-java/) | Trinta anos de bibliotecas ao alcance |
| 27 | [Macros](../../clojure/27-macros/) | O código também é um dado |
| 28 | [Namespaces e projeto](../../clojure/28-namespaces-and-projects/) | Dividir o programa em arquivos |
| 29 | [Testes](../../clojure/29-tests/) | O teste é quem confere por você |
| 30 | [Projeto final](../../clojure/30-final-project/) | Um programa inteiro, com tudo o que você aprendeu |

## Episódios de Lean

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](../../lean/01-names-and-functions/) | Uma linguagem para programar e provar |
| 02 | [Tipos](../../lean/02-types/) | Tudo tem tipo, até o tipo |
| 03 | [Números](../../lean/03-numbers/) | Três menos cinco é zero |
| 04 | [Decisões](../../lean/04-decisions/) | A condição pode ser uma afirmação |
| 05 | [Pares, listas e arrays](../../lean/05-lists-and-arrays/) | Lista para provar, array para rodar |
| 06 | [Texto](../../lean/06-text/) | Texto é um bloco de bytes com regras |
| 07 | [Casamento de padrões](../../lean/07-pattern-matching/) | Desenhe a forma e pegue as partes |
| 08 | [Recursão e término](../../lean/08-recursion/) | Toda recursão precisa ter fim |
| 09 | [Funções de ordem superior](../../lean/09-higher-order-functions/) | A função que recebe a regra |
| 10 | [Estruturas](../../lean/10-structures/) | Dados com nome e com garantia |
| 11 | [Tipos indutivos](../../lean/11-inductive-types/) | Diga todas as formas possíveis |
| 12 | [Option e Except](../../lean/12-option-and-except/) | A falha também é um valor |
| 13 | [Polimorfismo](../../lean/13-polymorphism/) | O tipo é mais um argumento |
| 14 | [Classes de tipos](../../lean/14-type-classes/) | Um contrato que Lean preenche sozinho |
| 15 | [Functor, Monad e do](../../lean/15-monads-and-do/) | O `do` que parece imperativo |
| 16 | [IO e programas](../../lean/16-programs/) | Da regra ao programa que roda |
| 17 | [Proposições são tipos](../../lean/17-propositions-as-types/) | A afirmação é o tipo, a prova é o valor |
| 18 | [As primeiras provas](../../lean/18-first-proofs/) | Conversar com o objetivo |
| 19 | [Implicação e para todo](../../lean/19-implication-and-forall/) | Suponha, use, conclua |
| 20 | [E, ou, não](../../lean/20-and-or-not/) | Montar e desmontar afirmações |
| 21 | [Igualdade](../../lean/21-equality/) | Trocar iguais por iguais |
| 22 | [simp](../../lean/22-simp/) | Simplificar até sobrar o óbvio |
| 23 | [Existe](../../lean/23-exists/) | Mostrar que existe é mostrar qual |
| 24 | [Indução](../../lean/24-induction/) | Um dominó prova infinitos casos |
| 25 | [Indução em listas](../../lean/25-induction-on-lists/) | Provar sobre listas de qualquer tamanho |
| 26 | [Aritmética automática](../../lean/26-arithmetic/) | Deixe a conta com a máquina |
| 27 | [Tipos dependentes](../../lean/27-dependent-types/) | O tipo que conhece o valor |
| 28 | [Provar um programa](../../lean/28-verified-queue/) | O programa e a prova de que ele está certo |
| 29 | [Confiança e limites](../../lean/29-trust-and-limits/) | Em que você confia quando Lean aceita |
| 30 | [Projeto final](../../lean/30-final-project/) | Ordenar, com garantia de ponta a ponta |

## Contato

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
