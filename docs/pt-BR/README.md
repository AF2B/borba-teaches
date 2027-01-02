# borba-teaches

Zig, Lean 4 e Clojure do zero: três séries, 109 episódios animados. Todo exemplo foi executado de verdade.

[![Site](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml/badge.svg?branch=main)](https://github.com/AF2B/borba-teaches/actions/workflows/site.yml)
[![Zig 0.17.1](https://img.shields.io/badge/Zig-0.17.1-0074D9?logo=zig&logoColor=white)](https://ziglang.org)
[![Lean 4.37.1](https://img.shields.io/badge/Lean-4.37.1-0074D9)](https://lean-lang.org)
[![Clojure 1.12.6](https://img.shields.io/badge/Clojure-1.12.6-0074D9?logo=clojure&logoColor=white)](https://clojure.org)
[![Java 25](https://img.shields.io/badge/Java-25-0074D9?logo=openjdk&logoColor=white)](https://openjdk.org/projects/jdk/25/)
[![109 episódios](https://img.shields.io/badge/epis%C3%B3dios-109-0074D9)](#episódios-de-zig)
[![Inglês e português](https://img.shields.io/badge/li%C3%A7%C3%B5es-en%20%7C%20pt--BR-0074D9)](https://af2b.github.io/borba-teaches/pt-BR/)

[English](../../README.md) | **Português (Brasil)**

> [!IMPORTANT]
> **Para aprender, abra o site: <https://af2b.github.io/borba-teaches/pt-BR/>**
>
> As pastas `zig/`, `lean/` e `clojure/` guardam aquilo de que o site é feito. O `lesson.pt-BR.txt` é escrito para o gerador: no site, ele é uma página animada.

O site abre em inglês. O botão no topo troca para português e continua na mesma aula. O código e a documentação dele são em inglês.

## Índice

- [Início rápido](#início-rápido)
- [O que cada episódio tem](#o-que-cada-episódio-tem)
- [Estrutura](#estrutura)
- [Como escrever um episódio](#como-escrever-um-episódio)
- [Conferências](#conferências)
- [Episódios de Zig](#episódios-de-zig)
- [Episódios de Lean](#episódios-de-lean)
- [Episódios de Clojure](#episódios-de-clojure)
- [Contato](#contato)

## Início rápido

Você precisa de Zig 0.17.1, de Lean 4.37.1 (pelo `elan`) e da CLI do Clojure com Java 25. O `make check` também usa `cljfmt`, `clj-kondo` e `zlint`, no PATH. As versões das bibliotecas estão fixadas em cada `deps.edn`. Rode os comandos na raiz do repositório.

```bash
make run
```

Monta o site e serve em <http://127.0.0.1:8930>. A primeira montagem leva alguns minutos, porque o Zig compila a própria biblioteca. Rode `make` para ver todos os alvos.

Um episódio também roda sozinho:

```bash
cd clojure && clojure -M -m episode01
```

```bash
cd lean/01-names-and-functions && lean Episode01.lean
```

```bash
cd zig/01-names-and-functions && zig run episode01.zig
```

## O que cada episódio tem

- Desenhos que avançam passo a passo.
- O que acontece por baixo dos panos.
- As formas de escrever cada coisa, com a saída real embaixo.
- Erros de propósito, com a mensagem real.
- O arquivo inteiro do código.

## Estrutura

```
zig/NN-assunto/       episodeNN.zig, a lição nos dois idiomas e um link para a página
lean/NN-assunto/      EpisodeNN.lean, a lição nos dois idiomas e um link para a página
clojure/NN-assunto/   episodeNN.clj, a lição nos dois idiomas e um link para a página
generator/            lê as lições, roda os exemplos, confere os desenhos, escreve as páginas
assets/               a página em volta dos episódios, o estilo e o player
assets/en/            a página inicial, os roadmaps e os textos da interface
assets/pt-BR/         os mesmos arquivos em português
docs/pt-BR/           esta página
site/                 o resultado, um arquivo HTML para cada idioma (fora do git)
```

## Como escrever um episódio

O `lesson.txt` é a fonte de uma página, não a página: a versão animada está no site. O `make build` também escreve, a partir dele, o `README.md` da pasta de cada episódio. Ele é Markdown com blocos que começam com `:::`, uma notação deste repositório que só o `generator/` lê. `:::scene` descreve um desenho, passo a passo.

O `lesson.txt` é o original, em inglês. O `lesson.pt-BR.txt` é a mesma lição em português: só os textos mudam. Os comandos, os blocos e os passos de cada desenho continuam iguais, porque as duas páginas mostram a mesma execução.

Um episódio novo também precisa de uma etapa em `assets/en/roadmap.edn` e em `assets/pt-BR/roadmap.edn`, que diz o que aprender em cada linguagem, em quais episódios, e quando seguir adiante.

O código nunca mora na lição: `:::code nome` copia uma declaração do arquivo de código, e `:::run` envia comandos para uma sessão real da linguagem. Zig não tem sessão, então os comandos viram um programa. A montagem é interrompida quando

- um exemplo falha, ou um exemplo marcado com `!` não falha;
- uma declaração não existe;
- uma lição não tem tradução, ou a tradução se afastou do original;
- em qualquer passo de um desenho, dois elementos se sobrepõem, uma seta cruza um elemento ou algo sai do quadro.

## Conferências

```bash
make check
```

Roda os formatadores, os lints, os testes, o compilador de Lean com avisos como erro e a montagem do site. Um episódio de Clojure que gera aviso de reflexão interrompe a montagem. Uma prova de Lean com `sorry` falha, exceto onde a lição mostra uma de propósito.

Cada push na `main` roda os testes e a montagem no GitHub Actions e atualiza o site.

## Episódios de Zig

Os primeiros 30 cobrem a linguagem. Do 31 em diante, quatro blocos vão mais fundo, e cada um termina com um projeto.

### A linguagem

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](https://af2b.github.io/borba-teaches/pt-BR/#zig-01) | Um programa pequeno e sem segredo |
| 02 | [Valores e tipos](https://af2b.github.io/borba-teaches/pt-BR/#zig-02) | O tipo se resolve antes de rodar |
| 03 | [Inteiros](https://af2b.github.io/borba-teaches/pt-BR/#zig-03) | O que acontece quando não cabe |
| 04 | [Conversões e vírgula](https://af2b.github.io/borba-teaches/pt-BR/#zig-04) | Converter é uma decisão escrita |
| 05 | [Decisões](https://af2b.github.io/borba-teaches/pt-BR/#zig-05) | Escolher e responder |
| 06 | [Laços](https://af2b.github.io/borba-teaches/pt-BR/#zig-06) | Repetir e saber parar |
| 07 | [Arrays](https://af2b.github.io/borba-teaches/pt-BR/#zig-07) | Caixas lado a lado |
| 08 | [Ponteiros](https://af2b.github.io/borba-teaches/pt-BR/#zig-08) | O endereço de um valor |
| 09 | [Slices](https://af2b.github.io/borba-teaches/pt-BR/#zig-09) | Uma janela para a memória |
| 10 | [Texto](https://af2b.github.io/borba-teaches/pt-BR/#zig-10) | Texto é uma fila de bytes |
| 11 | [Structs](https://af2b.github.io/borba-teaches/pt-BR/#zig-11) | Vários valores, um nome |
| 12 | [Enums](https://af2b.github.io/borba-teaches/pt-BR/#zig-12) | Uma lista fechada de possibilidades |
| 13 | [Unions marcadas](https://af2b.github.io/borba-teaches/pt-BR/#zig-13) | Um valor com várias formas |
| 14 | [Opcionais](https://af2b.github.io/borba-teaches/pt-BR/#zig-14) | Pode não ter nada aí |
| 15 | [Erros](https://af2b.github.io/borba-teaches/pt-BR/#zig-15) | Falhar faz parte da resposta |
| 16 | [defer e errdefer](https://af2b.github.io/borba-teaches/pt-BR/#zig-16) | Arrumar a bagunça no lugar certo |
| 17 | [Pilha e heap](https://af2b.github.io/borba-teaches/pt-BR/#zig-17) | Quem guarda e quem devolve |
| 18 | [Allocators](https://af2b.github.io/borba-teaches/pt-BR/#zig-18) | Quem chama decide de onde vem |
| 19 | [ArrayList](https://af2b.github.io/borba-teaches/pt-BR/#zig-19) | Um array que cresce |
| 20 | [Mapas](https://af2b.github.io/borba-teaches/pt-BR/#zig-20) | Achar pela chave |
| 21 | [Imprimir e ler](https://af2b.github.io/borba-teaches/pt-BR/#zig-21) | Escrever sem saber onde |
| 22 | [Arquivos e argumentos](https://af2b.github.io/borba-teaches/pt-BR/#zig-22) | Falar com o resto do computador |
| 23 | [comptime](https://af2b.github.io/borba-teaches/pt-BR/#zig-23) | Rodar antes de rodar |
| 24 | [Genéricos](https://af2b.github.io/borba-teaches/pt-BR/#zig-24) | Um tipo como argumento |
| 25 | [Funções como valores](https://af2b.github.io/borba-teaches/pt-BR/#zig-25) | Passar o que fazer |
| 26 | [Bytes e C](https://af2b.github.io/borba-teaches/pt-BR/#zig-26) | O lugar de cada byte |
| 27 | [Concorrência](https://af2b.github.io/borba-teaches/pt-BR/#zig-27) | Não ficar parado esperando |
| 28 | [Testes](https://af2b.github.io/borba-teaches/pt-BR/#zig-28) | Um programa que confere o outro |
| 29 | [Módulos e build](https://af2b.github.io/borba-teaches/pt-BR/#zig-29) | Mais de um arquivo |
| 30 | [Projeto final](https://af2b.github.io/borba-teaches/pt-BR/#zig-30) | Um relatório de verdade |

### Estruturas de dados

| # | Assunto | Título |
|---|---|---|
| 31 | [Fila circular](https://af2b.github.io/borba-teaches/pt-BR/#zig-31) | Uma fila que dá a volta |
| 32 | [Mapa hash por dentro](https://af2b.github.io/borba-teaches/pt-BR/#zig-32) | Da chave ao lugar |
| 33 | [Heap](https://af2b.github.io/borba-teaches/pt-BR/#zig-33) | O menor sempre em cima |
| 34 | [Árvore de busca](https://af2b.github.io/borba-teaches/pt-BR/#zig-34) | Menor à esquerda, maior à direita |
| 35 | [Lista ligada e cache LRU](https://af2b.github.io/borba-teaches/pt-BR/#zig-35) | Sai quem ninguém procura |

### Concorrência e rede

| # | Assunto | Título |
|---|---|---|
| 36 | [Threads e atomics](https://af2b.github.io/borba-teaches/pt-BR/#zig-36) | Vários núcleos, uma memória |
| 37 | [Esperar a vez](https://af2b.github.io/borba-teaches/pt-BR/#zig-37) | Dormir até ser chamado |
| 38 | [Cancelar e prazo](https://af2b.github.io/borba-teaches/pt-BR/#zig-38) | Saber a hora de desistir |
| 39 | [TCP](https://af2b.github.io/borba-teaches/pt-BR/#zig-39) | Um cano, não um correio |
| 40 | [Servidor HTTP](https://af2b.github.io/borba-teaches/pt-BR/#zig-40) | Atender todo mundo |

### Desempenho

| # | Assunto | Título |
|---|---|---|
| 41 | [Medir](https://af2b.github.io/borba-teaches/pt-BR/#zig-41) | O cronômetro também mente |
| 42 | [Cache do processador](https://af2b.github.io/borba-teaches/pt-BR/#zig-42) | O vizinho já veio junto |
| 43 | [SIMD](https://af2b.github.io/borba-teaches/pt-BR/#zig-43) | Trinta e dois por vez |
| 44 | [Um leitor veloz](https://af2b.github.io/borba-teaches/pt-BR/#zig-44) | Mais rápido, com a mesma resposta |

### Confiabilidade

| # | Assunto | Título |
|---|---|---|
| 45 | [Fuzzing](https://af2b.github.io/borba-teaches/pt-BR/#zig-45) | A entrada que ninguém imaginou |
| 46 | [Falha injetada](https://af2b.github.io/borba-teaches/pt-BR/#zig-46) | Quebrar antes que quebre |
| 47 | [Formato binário](https://af2b.github.io/borba-teaches/pt-BR/#zig-47) | Cada byte no seu lugar |
| 48 | [Gravar sem perder](https://af2b.github.io/borba-teaches/pt-BR/#zig-48) | E se a luz acabar agora? |
| 49 | [Banco chave-valor](https://af2b.github.io/borba-teaches/pt-BR/#zig-49) | Um banco de dados de verdade |

## Episódios de Lean

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](https://af2b.github.io/borba-teaches/pt-BR/#lean-01) | Uma linguagem para programar e provar |
| 02 | [Tipos](https://af2b.github.io/borba-teaches/pt-BR/#lean-02) | Tudo tem tipo, até o tipo |
| 03 | [Números](https://af2b.github.io/borba-teaches/pt-BR/#lean-03) | Três menos cinco é zero |
| 04 | [Decisões](https://af2b.github.io/borba-teaches/pt-BR/#lean-04) | A condição pode ser uma afirmação |
| 05 | [Pares, listas e arrays](https://af2b.github.io/borba-teaches/pt-BR/#lean-05) | Lista para provar, array para rodar |
| 06 | [Texto](https://af2b.github.io/borba-teaches/pt-BR/#lean-06) | Texto é um bloco de bytes com regras |
| 07 | [Casamento de padrões](https://af2b.github.io/borba-teaches/pt-BR/#lean-07) | Desenhe a forma e pegue as partes |
| 08 | [Recursão e término](https://af2b.github.io/borba-teaches/pt-BR/#lean-08) | Toda recursão precisa ter fim |
| 09 | [Funções de ordem superior](https://af2b.github.io/borba-teaches/pt-BR/#lean-09) | A função que recebe a regra |
| 10 | [Estruturas](https://af2b.github.io/borba-teaches/pt-BR/#lean-10) | Dados com nome e com garantia |
| 11 | [Tipos indutivos](https://af2b.github.io/borba-teaches/pt-BR/#lean-11) | Diga todas as formas possíveis |
| 12 | [Option e Except](https://af2b.github.io/borba-teaches/pt-BR/#lean-12) | A falha também é um valor |
| 13 | [Polimorfismo](https://af2b.github.io/borba-teaches/pt-BR/#lean-13) | O tipo é mais um argumento |
| 14 | [Classes de tipos](https://af2b.github.io/borba-teaches/pt-BR/#lean-14) | Um contrato que Lean preenche sozinho |
| 15 | [Functor, Monad e do](https://af2b.github.io/borba-teaches/pt-BR/#lean-15) | O `do` que parece imperativo |
| 16 | [IO e programas](https://af2b.github.io/borba-teaches/pt-BR/#lean-16) | Da regra ao programa que roda |
| 17 | [Proposições são tipos](https://af2b.github.io/borba-teaches/pt-BR/#lean-17) | A afirmação é o tipo, a prova é o valor |
| 18 | [As primeiras provas](https://af2b.github.io/borba-teaches/pt-BR/#lean-18) | Conversar com o objetivo |
| 19 | [Implicação e para todo](https://af2b.github.io/borba-teaches/pt-BR/#lean-19) | Suponha, use, conclua |
| 20 | [E, ou, não](https://af2b.github.io/borba-teaches/pt-BR/#lean-20) | Montar e desmontar afirmações |
| 21 | [Igualdade](https://af2b.github.io/borba-teaches/pt-BR/#lean-21) | Trocar iguais por iguais |
| 22 | [simp](https://af2b.github.io/borba-teaches/pt-BR/#lean-22) | Simplificar até sobrar o óbvio |
| 23 | [Existe](https://af2b.github.io/borba-teaches/pt-BR/#lean-23) | Mostrar que existe é mostrar qual |
| 24 | [Indução](https://af2b.github.io/borba-teaches/pt-BR/#lean-24) | Um dominó prova infinitos casos |
| 25 | [Indução em listas](https://af2b.github.io/borba-teaches/pt-BR/#lean-25) | Provar sobre listas de qualquer tamanho |
| 26 | [Aritmética automática](https://af2b.github.io/borba-teaches/pt-BR/#lean-26) | Deixe a conta com a máquina |
| 27 | [Tipos dependentes](https://af2b.github.io/borba-teaches/pt-BR/#lean-27) | O tipo que conhece o valor |
| 28 | [Provar um programa](https://af2b.github.io/borba-teaches/pt-BR/#lean-28) | O programa e a prova de que ele está certo |
| 29 | [Confiança e limites](https://af2b.github.io/borba-teaches/pt-BR/#lean-29) | Em que você confia quando Lean aceita |
| 30 | [Projeto final](https://af2b.github.io/borba-teaches/pt-BR/#lean-30) | Ordenar, com garantia de ponta a ponta |

## Episódios de Clojure

| # | Assunto | Título |
|---|---|---|
| 01 | [Nomes e funções](https://af2b.github.io/borba-teaches/pt-BR/#clojure-01) | A ação vem primeiro |
| 02 | [Valores e tipos](https://af2b.github.io/borba-teaches/pt-BR/#clojure-02) | O valor sabe o próprio tipo |
| 03 | [Números e operadores](https://af2b.github.io/borba-teaches/pt-BR/#clojure-03) | A divisão não perde nada |
| 04 | [Decisões](https://af2b.github.io/borba-teaches/pt-BR/#clojure-04) | Só `nil` e `false` dizem não |
| 05 | [Vetores e listas](https://af2b.github.io/borba-teaches/pt-BR/#clojure-05) | Vetor cresce no fim, lista cresce na frente |
| 06 | [Texto](https://af2b.github.io/borba-teaches/pt-BR/#clojure-06) | Texto não muda, nasce outro |
| 07 | [Mapas](https://af2b.github.io/borba-teaches/pt-BR/#clojure-07) | O mapa é o seu tipo de dado |
| 08 | [Conjuntos](https://af2b.github.io/borba-teaches/pt-BR/#clojure-08) | Está aqui ou não está? |
| 09 | [Estruturas persistentes](https://af2b.github.io/borba-teaches/pt-BR/#clojure-09) | Nada muda, e mesmo assim é rápido |
| 10 | [Desestruturação](https://af2b.github.io/borba-teaches/pt-BR/#clojure-10) | Desenhe o dado e pegue as partes |
| 11 | [Funções que recebem funções](https://af2b.github.io/borba-teaches/pt-BR/#clojure-11) | Função também é valor |
| 12 | [Recursão e loop](https://af2b.github.io/borba-teaches/pt-BR/#clojure-12) | Repetir é resolver um problema menor |
| 13 | [Sequências](https://af2b.github.io/borba-teaches/pt-BR/#clojure-13) | Uma interface para percorrer tudo |
| 14 | [Preguiça](https://af2b.github.io/borba-teaches/pt-BR/#clojure-14) | Só o que alguém pediu é calculado |
| 15 | [reduce](https://af2b.github.io/borba-teaches/pt-BR/#clojure-15) | Muitos viram um |
| 16 | [Encadear passos](https://af2b.github.io/borba-teaches/pt-BR/#clojure-16) | O cano entre as funções |
| 17 | [Ferramentas de coleção](https://af2b.github.io/borba-teaches/pt-BR/#clojure-17) | A pergunta já tem uma função |
| 18 | [nil e ausência](https://af2b.github.io/borba-teaches/pt-BR/#clojure-18) | A ausência tem nome: `nil` |
| 19 | [Erros](https://af2b.github.io/borba-teaches/pt-BR/#clojure-19) | A falha também é um dado, com motivo |
| 20 | [Spec](https://af2b.github.io/borba-teaches/pt-BR/#clojure-20) | Confira na entrada, confie depois |
| 21 | [Multimétodos](https://af2b.github.io/borba-teaches/pt-BR/#clojure-21) | Um nome, um corpo para cada caso |
| 22 | [Protocolos e records](https://af2b.github.io/borba-teaches/pt-BR/#clojure-22) | Um contrato que vários tipos cumprem |
| 23 | [Estado com atom](https://af2b.github.io/borba-teaches/pt-BR/#clojure-23) | O valor não muda, a referência sim |
| 24 | [Concorrência](https://af2b.github.io/borba-teaches/pt-BR/#clojure-24) | Várias coisas ao mesmo tempo |
| 25 | [Arquivos e efeitos](https://af2b.github.io/borba-teaches/pt-BR/#clojure-25) | O mundo fica na borda |
| 26 | [Java por dentro](https://af2b.github.io/borba-teaches/pt-BR/#clojure-26) | Trinta anos de bibliotecas ao alcance |
| 27 | [Macros](https://af2b.github.io/borba-teaches/pt-BR/#clojure-27) | O código também é um dado |
| 28 | [Namespaces e projeto](https://af2b.github.io/borba-teaches/pt-BR/#clojure-28) | Dividir o programa em arquivos |
| 29 | [Testes](https://af2b.github.io/borba-teaches/pt-BR/#clojure-29) | O teste é quem confere por você |
| 30 | [Projeto final](https://af2b.github.io/borba-teaches/pt-BR/#clojure-30) | Um programa inteiro, com tudo o que você aprendeu |

## Contato

[GitHub](https://github.com/AF2B) · [GitLab](https://gitlab.com/andre.borbaaf2b) · [Codeberg](https://codeberg.org/Borba) · [andre.borbaaf2b@gmail.com](mailto:andre.borbaaf2b@gmail.com)
