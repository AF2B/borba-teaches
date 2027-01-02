# borba-teaches

Clojure do zero e Lean 4 do zero: duas séries de 30 episódios animados. Todo exemplo foi executado de verdade.

[![Site](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml/badge.svg?branch=main)](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml)
[![Clojure 1.12.6](https://img.shields.io/badge/Clojure-1.12.6-0074D9?logo=clojure&logoColor=white)](https://clojure.org)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-0074D9)](https://lean-lang.org)
[![Java 25](https://img.shields.io/badge/Java-25-0074D9?logo=openjdk&logoColor=white)](https://openjdk.org/projects/jdk/25/)
[![60 episódios](https://img.shields.io/badge/epis%C3%B3dios-60-0074D9)](#episódios-de-clojure)
[![Lições em português](https://img.shields.io/badge/li%C3%A7%C3%B5es-pt--BR-0074D9)](#o-que-cada-episódio-tem)

[English](../../README.md) | **Português (Brasil)**

> [!IMPORTANT]
> **Para aprender, abra o site: <https://af2b.github.io/borba-teaches/>**
>
> As pastas `clojure/` e `lean/` guardam aquilo de que o site é feito. O `lesson.txt` é escrito para o gerador: no site, ele é uma página animada.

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
clojure/NN-assunto/   episodeNN.clj, lesson.txt e um link para a página
lean/NN-assunto/      EpisodeNN.lean, lesson.txt e um link para a página
generator/            lê as lições, roda os exemplos, confere os desenhos, escreve a página
assets/               a página em volta dos episódios, o estilo, o player e o roadmap
docs/pt-BR/           esta página
site/                 o resultado, um arquivo HTML (fora do git)
```

## Como escrever um episódio

O `lesson.txt` é a fonte de uma página, não a página: a versão animada está no site. O `make build` também escreve, a partir dele, o `README.md` da pasta de cada episódio. Ele é Markdown com blocos que começam com `:::`, uma notação deste repositório que só o `generator/` lê. `:::scene` descreve um desenho, passo a passo.

O código nunca mora na lição: `:::code nome` copia uma declaração do arquivo de código, e `:::run` envia comandos para uma sessão real da linguagem. A montagem é interrompida quando

- um exemplo falha, ou um exemplo marcado com `!` não falha;
- uma declaração não existe;
- em qualquer passo de um desenho, dois elementos se sobrepõem, uma seta cruza um elemento ou algo sai do quadro.

## Conferências

```bash
make check
```

Roda o formatador, o lint, os testes, o compilador de Lean com avisos como erro e a montagem do site. Um episódio de Clojure que gera aviso de reflexão interrompe a montagem. Uma prova de Lean com `sorry` falha, exceto onde a lição mostra uma de propósito.

Cada push na `main` roda os testes e a montagem no GitHub Actions e atualiza o site.

## Episódios de Clojure

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](https://af2b.github.io/borba-teaches/#clojure-01) | A ação vem primeiro |
| 02 | [Valores e tipos](https://af2b.github.io/borba-teaches/#clojure-02) | O valor sabe o próprio tipo |
| 03 | [Números e operadores](https://af2b.github.io/borba-teaches/#clojure-03) | A divisão não perde nada |
| 04 | [Decisões](https://af2b.github.io/borba-teaches/#clojure-04) | Só `nil` e `false` dizem não |
| 05 | [Vetores e listas](https://af2b.github.io/borba-teaches/#clojure-05) | Vetor cresce no fim, lista cresce na frente |
| 06 | [Texto](https://af2b.github.io/borba-teaches/#clojure-06) | Texto não muda, nasce outro |
| 07 | [Mapas](https://af2b.github.io/borba-teaches/#clojure-07) | O mapa é o seu tipo de dado |
| 08 | [Conjuntos](https://af2b.github.io/borba-teaches/#clojure-08) | Está aqui ou não está? |
| 09 | [Estruturas persistentes](https://af2b.github.io/borba-teaches/#clojure-09) | Nada muda, e mesmo assim é rápido |
| 10 | [Desestruturação](https://af2b.github.io/borba-teaches/#clojure-10) | Desenhe o dado e pegue as partes |
| 11 | [Funções que recebem funções](https://af2b.github.io/borba-teaches/#clojure-11) | Função também é valor |
| 12 | [Recursão e loop](https://af2b.github.io/borba-teaches/#clojure-12) | Repetir é resolver um problema menor |
| 13 | [Sequências](https://af2b.github.io/borba-teaches/#clojure-13) | Uma interface para percorrer tudo |
| 14 | [Preguiça](https://af2b.github.io/borba-teaches/#clojure-14) | Só o que alguém pediu é calculado |
| 15 | [reduce](https://af2b.github.io/borba-teaches/#clojure-15) | Muitos viram um |
| 16 | [Encadear passos](https://af2b.github.io/borba-teaches/#clojure-16) | O cano entre as funções |
| 17 | [Ferramentas de coleção](https://af2b.github.io/borba-teaches/#clojure-17) | A pergunta já tem uma função |
| 18 | [nil e ausência](https://af2b.github.io/borba-teaches/#clojure-18) | A ausência tem nome: `nil` |
| 19 | [Erros](https://af2b.github.io/borba-teaches/#clojure-19) | A falha também é um dado, com motivo |
| 20 | [Spec](https://af2b.github.io/borba-teaches/#clojure-20) | Confira na entrada, confie depois |
| 21 | [Multimétodos](https://af2b.github.io/borba-teaches/#clojure-21) | Um nome, um corpo para cada caso |
| 22 | [Protocolos e records](https://af2b.github.io/borba-teaches/#clojure-22) | Um contrato que vários tipos cumprem |
| 23 | [Estado com atom](https://af2b.github.io/borba-teaches/#clojure-23) | O valor não muda, a referência sim |
| 24 | [Concorrência](https://af2b.github.io/borba-teaches/#clojure-24) | Várias coisas ao mesmo tempo |
| 25 | [Arquivos e efeitos](https://af2b.github.io/borba-teaches/#clojure-25) | O mundo fica na borda |
| 26 | [Java por dentro](https://af2b.github.io/borba-teaches/#clojure-26) | Trinta anos de bibliotecas ao alcance |
| 27 | [Macros](https://af2b.github.io/borba-teaches/#clojure-27) | O código também é um dado |
| 28 | [Namespaces e projeto](https://af2b.github.io/borba-teaches/#clojure-28) | Dividir o programa em arquivos |
| 29 | [Testes](https://af2b.github.io/borba-teaches/#clojure-29) | O teste é quem confere por você |
| 30 | [Projeto final](https://af2b.github.io/borba-teaches/#clojure-30) | Um programa inteiro, com tudo o que você aprendeu |

## Episódios de Lean

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](https://af2b.github.io/borba-teaches/#lean-01) | Uma linguagem para programar e provar |
| 02 | [Tipos](https://af2b.github.io/borba-teaches/#lean-02) | Tudo tem tipo, até o tipo |
| 03 | [Números](https://af2b.github.io/borba-teaches/#lean-03) | Três menos cinco é zero |
| 04 | [Decisões](https://af2b.github.io/borba-teaches/#lean-04) | A condição pode ser uma afirmação |
| 05 | [Pares, listas e arrays](https://af2b.github.io/borba-teaches/#lean-05) | Lista para provar, array para rodar |
| 06 | [Texto](https://af2b.github.io/borba-teaches/#lean-06) | Texto é um bloco de bytes com regras |
| 07 | [Casamento de padrões](https://af2b.github.io/borba-teaches/#lean-07) | Desenhe a forma e pegue as partes |
| 08 | [Recursão e término](https://af2b.github.io/borba-teaches/#lean-08) | Toda recursão precisa ter fim |
| 09 | [Funções de ordem superior](https://af2b.github.io/borba-teaches/#lean-09) | A função que recebe a regra |
| 10 | [Estruturas](https://af2b.github.io/borba-teaches/#lean-10) | Dados com nome e com garantia |
| 11 | [Tipos indutivos](https://af2b.github.io/borba-teaches/#lean-11) | Diga todas as formas possíveis |
| 12 | [Option e Except](https://af2b.github.io/borba-teaches/#lean-12) | A falha também é um valor |
| 13 | [Polimorfismo](https://af2b.github.io/borba-teaches/#lean-13) | O tipo é mais um argumento |
| 14 | [Classes de tipos](https://af2b.github.io/borba-teaches/#lean-14) | Um contrato que Lean preenche sozinho |
| 15 | [Functor, Monad e do](https://af2b.github.io/borba-teaches/#lean-15) | O `do` que parece imperativo |
| 16 | [IO e programas](https://af2b.github.io/borba-teaches/#lean-16) | Da regra ao programa que roda |
| 17 | [Proposições são tipos](https://af2b.github.io/borba-teaches/#lean-17) | A afirmação é o tipo, a prova é o valor |
| 18 | [As primeiras provas](https://af2b.github.io/borba-teaches/#lean-18) | Conversar com o objetivo |
| 19 | [Implicação e para todo](https://af2b.github.io/borba-teaches/#lean-19) | Suponha, use, conclua |
| 20 | [E, ou, não](https://af2b.github.io/borba-teaches/#lean-20) | Montar e desmontar afirmações |
| 21 | [Igualdade](https://af2b.github.io/borba-teaches/#lean-21) | Trocar iguais por iguais |
| 22 | [simp](https://af2b.github.io/borba-teaches/#lean-22) | Simplificar até sobrar o óbvio |
| 23 | [Existe](https://af2b.github.io/borba-teaches/#lean-23) | Mostrar que existe é mostrar qual |
| 24 | [Indução](https://af2b.github.io/borba-teaches/#lean-24) | Um dominó prova infinitos casos |
| 25 | [Indução em listas](https://af2b.github.io/borba-teaches/#lean-25) | Provar sobre listas de qualquer tamanho |
| 26 | [Aritmética automática](https://af2b.github.io/borba-teaches/#lean-26) | Deixe a conta com a máquina |
| 27 | [Tipos dependentes](https://af2b.github.io/borba-teaches/#lean-27) | O tipo que conhece o valor |
| 28 | [Provar um programa](https://af2b.github.io/borba-teaches/#lean-28) | O programa e a prova de que ele está certo |
| 29 | [Confiança e limites](https://af2b.github.io/borba-teaches/#lean-29) | Em que você confia quando Lean aceita |
| 30 | [Projeto final](https://af2b.github.io/borba-teaches/#lean-30) | Ordenar, com garantia de ponta a ponta |

## Contato

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
