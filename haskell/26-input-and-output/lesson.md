# Falar com o mundo é montar uma receita
topic: IO
> Uma função comum só calcula. Ler arquivo ou imprimir muda o mundo, e o tipo avisa: `IO`. Um valor `IO` é uma receita, e só o `main` é executado.

:::scene 250 Ter a receita não é cozinhar
tag card 110 60 putStrLn "oi" :dark
text k 126 105 valor do tipo IO ()
cube main 340 75 main
arrow a 204,60 280,60
frame screen 240 180 220 56
text -out 350 210 oi
step Um valor como outro qualquer | `putStrLn "oi"` descreve o que fazer. Guardar numa lista ou passar adiante não imprime nada.
step Ela entra no `main` | O programa é uma receita só, chamada `main`, feita de receitas menores.
  card :blue
  . main :blue
step Só então acontece | Quem executa é o sistema, ao rodar o programa.
  show out
:::
:::run
let greet = putStrLn "oi"
let twice = [greet, greet]
length twice
sequence_ twice
:type greet
:::
`length twice` contou duas receitas e não imprimiu nada.

## O `do` encaixa receitas em ordem
<<<
:::code showReport
:::
---
:::read
result <- readSafely path | Executa e dá nome ao resultado.
let summary = report content | Nome para um valor comum. Não executa nada.
putStrLn ... | Executa e ignora o resultado.
IO String | Uma receita que, executada, entrega uma `String`.
IO () | Uma receita que só interessa pelo efeito.
:::
>>>
`<-` só existe para ações. Com valor comum, use `let`. Trocar um pelo outro é o erro mais comum de quem começa:
:::run
!putStrLn ("lido: " ++ readFile "orders.txt")
readFile "orders.txt" >>= putStrLn . report
:::
`readFile` devolve uma receita, não um texto. É preciso executá-la para ter o texto.

## Núcleo puro, borda com efeito
:::scene 260 Onde fica cada coisa
frame world 15 50 450 180 borda: IO
frame core 155 90 170 110 núcleo puro
text rule 240 145 report
tag file 80 145 arquivo :dark
tag screen 400 145 tela :dark
arrow in 138,145 200,145
arrow out 280,145 360,145
step A borda lê | Arquivo, rede, relógio, teclado: tudo o que pode mudar ou falhar.
  file :blue
step O núcleo calcula | `report` recebe um texto e devolve um texto. Testar é chamar e comparar.
  core :blue
  file :dark
step A borda escreve | O efeito fica fino e fácil de conferir. A regra não sabe que existe arquivo.
  core :ghost
  screen :blue
:::
<<<
:::code report
:::
---
:::run
report "coffee 2\ntea 1"
:::
>>>

## O arquivo pode não existir
Falhas do mundo de fora chegam como *exceção*. `try` transforma em `Either`, e daí em diante vale o episódio 20.
<<<
:::code readSafely
:::
---
:::run
!readFile "missing.txt"
showReport "missing.txt"
showReport "orders.txt"
:::
>>>
Trate só a exceção que você espera, aqui `IOException`. Capturar todas esconde defeito e impede o programa de ser interrompido.

## Ações para o dia a dia
:::ways
Uma ação por item | `mapM_` descarta os resultados. | - | mapM_ print [1, 2]
Guardar os resultados | `traverse` executa todas e devolve a lista. | - | traverse (\n -> pure (n * 2)) [1, 2, 3]
Só se a condição valer | `when` vem de `Control.Monad`. | - | Control.Monad.when (3 > 2) (putStrLn "yes")
Mudar o resultado | `fmap` funciona em `IO` também. | - | fmap (length . lines) (readFile "orders.txt")
:::
Para ler o teclado existe `getLine`, e para os argumentos do programa, `getArgs`, do módulo `System.Environment`.
Em arquivo grande, evite este `readFile`: ele lê aos poucos e pode segurar o arquivo aberto. Prefira `Data.Text.IO.readFile`, que lê tudo de uma vez, ou uma biblioteca de *streaming*.
