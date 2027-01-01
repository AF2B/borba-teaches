# Da regra ao programa que roda
topic: IO e programas
> Em Clojure, o efeito acontece na hora da chamada. Em Lean, uma ação é uma *receita*, do tipo `IO`, e só quem executa é o programa. O núcleo puro fica separado, e é sobre ele que se prova.

:::scene 260 O que se prova e o que se testa
frame world 15 50 450 180 IO: testar
frame core 155 90 170 110 puro: provar
tag rule 240 145 report :dark
tag file 80 145 arquivo :dark
tag screen 400 145 tela :dark
arrow in 138,145 190,145
arrow out 290,145 360,145
step A borda conversa com o mundo | Arquivo que some, disco cheio. Nenhuma prova evita isso.
  file :blue
step O núcleo só calcula | `report` é uma função comum. Dá para demonstrar propriedades dela.
  file :dark
  rule :blue
step Quanto menor a borda, melhor | O que sai dela não precisa de arquivo para ser conferido.
  rule :dark
  screen :blue
:::
<<<
:::code report;showReport
:::
---
:::run
#eval report "coffee 2\ntea 1"
#eval showReport "orders.txt"
#eval showReport "missing.txt"
:::
>>>
:::read
IO Unit | Uma ação sem resposta. `Unit` é um tipo com um valor só, `()`. Faz o papel do `nil` que o `println` devolve.
let content ← ... | Executa a ação e dá nome ao resultado.
let x := ... | Só um nome. Não executa nada.
try ... catch | Trata a falha de uma ação.
:::

## O `main`
<<<
:::code main
:::
---
:::run
#eval main []
#eval main ["orders.txt"]
:::
O número devolvido é o código de saída. Zero quer dizer que deu certo.
>>>
Sem criar projeto, dá para rodar um arquivo direto, passando os argumentos: `lean --run Episode16.lean orders.txt`.

## O projeto: lake
:::scene 230 Do arquivo ao executável
tag src 60 115 .lean :dark
cube lake 200 115 | lake build
tag -olean 390 60 .olean :dark
tag -exe 390 170 executável :blue
arrow a 102,115 142,115
arrow -b 258,95 344,68
arrow -c 258,135 318,160
step O `lake` lê o projeto | É o `cabal` do Lean: dependências, versões, alvos.
step Um `.olean` por módulo | O resultado já conferido. Quem importa não verifica tudo de novo.
  show b
  . show olean
step E um programa nativo | Lean gera C, e o compilador de C faz o executável.
  show c
  . show exe
:::
:::read
lake new shop | Cria a pasta com um projeto pronto.
lake build | Confere e compila.
lake exe shop orders.txt | Compila e roda.
lakefile.toml | O nome do projeto, os alvos e as dependências.
lean-toolchain | A versão exata do Lean. O `elan` baixa e usa essa.
import Shop.Price | Usa o módulo do arquivo `Shop/Price.lean`.
:::

## Ações comuns
:::ways
Imprimir | `println` pula a linha. `eprintln` vai para a saída de erro. | - | #eval IO.println "ready"
Escrever várias | Uma ação por item. | - | #eval [1, 2].forM fun n => IO.println s!"item {n}"
Ler as linhas | Devolve um `Array`. | - | #eval do let lines ← IO.FS.lines "orders.txt"; return lines.size
Falhar com mensagem | O `throw` de `IO` usa `IO.userError`. | - | #eval (throw (IO.userError "no stock") : IO Unit) <|> IO.println "recovered"
:::

## Fim da primeira metade
Até aqui, Lean foi uma linguagem funcional. A partir do próximo episódio, os mesmos tipos e as mesmas funções passam a carregar afirmações, e um programa que compila passa a ser uma demonstração.
