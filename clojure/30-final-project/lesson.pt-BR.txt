# Um programa inteiro, com tudo o que você aprendeu
topic: Projeto final
> Ler um arquivo de pedidos, recusar as linhas ruins com motivo, somar por cliente e conferir que nenhum centavo sumiu.

:::scene 300 O caminho de um pedido
frame edge 10 45 460 235 borda: -main
frame core 95 85 290 170 núcleo puro
tag file 52 170 csv :dark
tag parse 135 170 ler :dark
tag sum 212 170 somar :dark
tag write 318 170 mostrar :dark
tag out 428 170 tela :dark
arrow -bad 135,190 135,222
text -no 150 238 recusas :red
step O arquivo chega cru | `-main` abre o arquivo e entrega as linhas. É a única função que toca o mundo.
  file :blue
step Cada linha é conferida | Vira um pedido, ou uma recusa com o número da linha e o motivo.
  file :dark
  parse :blue
  . show no bad
step Os pedidos bons são somados | Um mapa de cliente para total. O dinheiro é inteiro, em centavos.
  parse :dark
  sum :blue
step O relatório sai como texto | Só no fim a borda imprime. Todo o miolo pode ser testado sem arquivo.
  sum :dark
  write :blue
  . out :blue
:::

## A forma dos dados primeiro
Antes das funções, decida com que dados elas conversam.
:::read
{:customer "ana", :cents 1250} | Um pedido.
{:ok pedido} | A linha foi aceita.
{:error {:line 3, :reason :no-customer}} | A linha foi recusada, e por quê.
{:orders [...], :refusals [...]} | O arquivo inteiro, separado.
:::

## Ler sem perder nada
<<<
:::code parse-order;parse-all
:::
---
:::file orders.csv
:::
:::run
(parse-order 1 "ana, 1250")
(parse-order 3 ", 500")
(parse-order 5 "caio, ten")
(parse-order 6 "only one field")
(parse-order 7 "bia, 99999999999999999999")
:::
>>>
Repare que não existe “linha ignorada”. O que não vira pedido aparece no relatório, com o motivo. E o número grande demais é recusado, porque `parse-long` devolve `nil` quando o valor não cabe.

## A regra cabe numa linha
<<<
:::code totals
:::
---
:::code report;explain
:::
>>>
O `sorted-map` deixa os clientes sempre na mesma ordem. Um relatório que muda de ordem a cada vez não pode ser comparado com o de ontem.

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
:::code conserves-money?;small-cases
:::
---
:::run
(count small-cases)
(every? conserves-money? small-cases)
:::
>>>
São todas as listas de até três pedidos, com dois clientes e três valores: 259 casos. É um teste *exaustivo* nesse tamanho, não uma prova para todos os tamanhos. A série de Lean mostra como provar.

## O que você já sabe fazer
:::read
Modelar | Mapas, vetores, conjuntos, keywords, spec na entrada.
Transformar | `map`, `filter`, `reduce`, setas, transducers.
Tratar falha | `nil` para ausência, mapa de erro com motivo, exceção na borda.
Abrir para casos novos | Multimétodos e protocolos.
Lidar com o tempo | Atom, future, transação.
Falar com o mundo | Efeitos na borda, núcleo puro, Java quando precisar.
Organizar | Namespaces, `deps.edn`, testes de exemplo e de propriedade.
:::
O próximo passo está no [roadmap](#roadmap).
