# Um programa inteiro, com tudo o que você aprendeu
topic: Projeto final
> Ler um arquivo de pedidos, recusar as linhas ruins com motivo, somar por cliente e provar para si mesmo que nenhum centavo sumiu.

:::scene 300 O caminho de um pedido
frame edge 10 45 460 235 borda: IO
frame core 95 85 290 170 núcleo puro
tag file 52 170 csv :dark
tag parse 135 170 ler :dark
tag sum 212 170 somar :dark
tag write 318 170 mostrar :dark
tag out 428 170 tela :dark
arrow bad 135,190 135,222
text -no 150 238 recusas :red
step O arquivo chega cru | `main` lê o texto. Pode falhar, então vem num `Either`.
  file :blue
step Cada linha é conferida | Vira um `Order` ou uma `Refusal` com o número da linha e o motivo.
  file :dark
  parse :blue
  . show no
step Os pedidos bons são somados | Um `Map` de cliente para total. O dinheiro é inteiro, em centavos.
  parse :dark
  sum :blue
step O relatório sai como texto | Só no fim a borda imprime. Todo o miolo pode ser testado sem arquivo.
  sum :dark
  write :blue
  . out :blue
:::

## Os tipos primeiro
Comece pelo que existe no problema, não pelas funções.
<<<
:::code Cents;Order
:::
---
:::code Reason;Refusal
:::
>>>

## Ler sem perder nada
<<<
:::code parseOrder;parseAll
:::
---
:::file orders.csv
:::
:::run
:set -XOverloadedStrings
parseOrder "ana, 1250"
parseOrder ", 500"
parseOrder "caio, ten"
parseOrder "only one field"
:::
>>>
Repare que não existe “linha ignorada”. O que não vira pedido aparece no relatório, com o motivo.

## A regra cabe numa linha
<<<
:::code totals
:::
---
:::code report
:::
>>>

## Conferir a regra, não o exemplo
:::scene 240 Conservação: as partes somam o todo
tag a 60 60 ana 1250 :dark
tag b 60 110 bia 300 :dark
tag c 60 160 ana 990 :dark
tag -x 240 85 ana 2240 :blue
tag -y 240 140 bia 300 :blue
text -l 90 215 2540
text -r 320 215 2540
text -eq 205 215 = :green
arrow -p 124,75 172,82
arrow -q 118,115 176,136
arrow -s 118,155 172,100
step Os pedidos entram | Somando direto, dá 2540 centavos.
  show l
step Os totais por cliente | Agrupados e somados, precisam dar o mesmo.
  show p q s
  . show x y
  . show r
step Vale para qualquer lista | Se um agrupamento perder ou repetir um pedido, os dois lados ficam diferentes.
  show eq
:::
<<<
:::code conservesMoney;smallCases
:::
---
:::run
length smallCases
all conservesMoney smallCases
:::
>>>
São todas as listas de até três pedidos, com dois clientes e três valores: 259 casos. É um teste *exaustivo* nesse tamanho, não uma prova para todos os tamanhos. A série de Lean mostra como provar.

## O que você já sabe fazer
:::read
Modelar | Tipos com casos, registros, `newtype` com regra.
Transformar | Recursão, `map`, `filter`, dobras, composição.
Tratar falha | `Maybe`, `Either`, todos os erros de uma vez.
Abstrair | Classes, monoides, functor, applicative, monad.
Falar com o mundo | `IO` na borda, núcleo puro.
Organizar | Módulos, cabal, testes de exemplo e de propriedade.
:::
O próximo passo está no [roadmap](#roadmap).
