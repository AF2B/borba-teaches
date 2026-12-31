# Achar pelo nome, não pela posição
topic: Map e Set
> `Map` liga chaves a valores. `Set` guarda valores sem repetição. Os dois respondem rápido mesmo com milhões de itens, e ficam sempre em ordem.

:::scene 300 Procurar `"tea"` em sete chaves
tag root 240 45 juice :dark
tag l 120 130 cake :dark
tag r 360 130 tea :dark
tag a 60 215 bread :dark
tag b 180 215 coffee :dark
tag c 305 215 milk :dark
tag d 415 215 water :dark
arrow x 215,65 140,110
arrow y 265,65 340,110
arrow z 108,150 75,195
arrow w 132,150 165,195
arrow u 347,150 318,195
arrow v 373,150 402,195
text n 240 275 comparações: 0
step Uma árvore em ordem | À esquerda, o que vem antes no alfabeto. À direita, o que vem depois.
step `tea` vem depois de `juice` | Vai para a direita. Metade das chaves saiu da busca.
  root :blue
  . n = comparações: 1
step Achou | Com sete chaves, no máximo três comparações. Com um milhão, por volta de vinte.
  r :green
  . n = comparações: 2
:::
<<<
:::code stock
:::
---
:::run
Map.lookup "tea" stock
Map.lookup "cake" stock
Map.findWithDefault 0 "cake" stock
Map.member "bread" stock
:::
>>>
`lookup` devolve `Maybe`: a chave pode não existir. Existe também o operador `!`, que derruba o programa nesse caso. Evite.

## Mudar é criar outro
:::run
Map.insert "cake" 5 stock
Map.adjust (subtract 1) "tea" stock
Map.delete "bread" stock
stock
:::
O último mostra que `stock` não mudou. Como na árvore do episódio 17, só o caminho até a chave é refeito; o resto é compartilhado.

## Agrupar em uma linha
<<<
:::code soldByProduct
:::
---
:::run
soldByProduct [("coffee", 2), ("tea", 1), ("coffee", 3)]
:::
>>>
`fromListWith` recebe a função que junta valores da mesma chave. Com `(+)`, soma. Com `(++)`, reúne listas. É a resposta para quase todo “total por alguma coisa”.
:::ways
Juntar dois mapas | A função decide o que fazer quando a chave está nos dois. | - | Map.unionWith (+) stock (Map.fromList [("tea", 2)])
Combinar com regra | Aqui, tirar o vendido do estoque. | afterSales | afterSales stock (Map.fromList [("tea", 1)])
Escolher e mudar | `Map.filter` e `fmap` mantêm as chaves. | - | Map.filter (> 0) stock
Percorrer em ordem | `toList` devolve os pares pela ordem das chaves. | - | Map.toList stock
:::

## `Set`: só importa se está ou não
:::run
Set.fromList [3, 1, 3, 2]
Set.member 2 (Set.fromList [1, 2, 3])
Set.union (Set.fromList "abc") (Set.fromList "cd")
unknown (Map.fromList [("cake", 1), ("tea", 1)])
:::
Para tirar repetidos de uma lista grande, passe por um `Set`. A função `nub`, de `Data.List`, compara todos com todos e fica lenta.

## Qual estrutura usar
:::read
Lista | Percorrer uma vez, na ordem.
Map.Strict | Buscar por chave, manter ordenado.
IntMap | O mesmo, com chave `Int`: mais rápido.
Set | Pertence ou não, sem repetição.
Seq | Fila: pôr e tirar dos dois lados.
Vector | Acesso por posição e muitos números. Vem da biblioteca `vector`.
:::
Use `Data.Map.Strict`, não `Data.Map`. A versão estrita calcula o valor ao guardar. A outra guarda promessas, e um contador vira uma pilha de somas por fazer.
