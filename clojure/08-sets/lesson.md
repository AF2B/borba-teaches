# Está aqui ou não está?
topic: Conjuntos
> Um conjunto guarda valores sem repetir e responde uma pergunta muito depressa: este valor faz parte? Serve para listas de opções, para tirar repetidos e para comparar grupos.

<<<
:::scene 220 `(conj #{1 2} 3)`
caption: Valor novo entra.
frame box 190 50 250 110 conjunto
tag a 250 105 1 :dark
tag b 315 105 2 :dark
tag in 80 105 3 :blue
step
step
  in @ 380 105
step
:::
---
:::scene 220 `(conj #{1 2} 2)`
caption: Valor que já estava não muda nada, e não é erro.
frame box 190 50 250 110 conjunto
tag a 250 105 1 :dark
tag b 315 105 2 :dark
tag in 80 105 2 :blue
step
step
  in :ghost
  . b :green
step
:::
>>>
:::run
(conj #{1 2} 3)
(conj #{1 2} 2)
(set [1 2 1 3 2])
!#{1 1}
:::
Escrever um repetido à mão é erro, porque só pode ser engano. Para juntar dados que talvez repitam, use `set`. Repare também na ordem do resultado: o conjunto não promete nenhuma.

## Perguntar
<<<
:::code paid-statuses;paid?
:::
---
:::run
(paid? {:status :shipped})
(paid? {:status :open})
(contains? paid-statuses :paid)
:::
>>>
Um conjunto com as opções válidas, definido num lugar só, é o jeito comum de representar uma lista fechada de estados.
O conjunto também é uma função. Ele devolve o próprio valor, ou `nil`:
:::run
(#{:a :b} :a)
(#{:a :b} :z)
(filter #{:a :b} [:a :z :b :a])
(some #{:late :lost} [:paid :lost])
:::
Cuidado com `false` e `nil` dentro do conjunto: o valor devolvido é falso mesmo estando lá. Nesse caso, pergunte com `contains?`.

## Comparar grupos
As três operações vêm de `clojure.set`.
:::scene 280 Pedido e estoque
frame want 20 50 200 190 pedido
frame have 260 50 200 190 estoque
tag tea 110 95 :tea :dark
tag coffee 120 145 :coffee :dark
tag coffee2 360 145 :coffee :dark
tag bread 360 95 :bread :dark
text t 240 262 dois conjuntos
step Dois grupos | O que o cliente quer e o que existe na loja.
step Interseção | O que está nos dois.
  coffee :green
  coffee2 :green
  t = intersection
step Diferença | O que o cliente quer e *não* existe. A ordem importa: pedido menos estoque.
  coffee :ghost
  coffee2 :dark
  tea :red
  t = difference
step União | Tudo, sem repetir.
  tea :blue
  coffee :blue
  coffee2 :ghost
  bread :blue
  t = union
:::
<<<
:::code missing-items
:::
---
:::run
(missing-items #{:tea :coffee} #{:coffee :bread})
(set/intersection #{:tea :coffee} #{:coffee :bread})
(set/union #{:tea :coffee} #{:coffee :bread})
(set/subset? #{:tea} #{:tea :coffee})
:::
>>>

## Outros usos
:::ways
Achar repetidos | Se o conjunto ficou menor, algo repetia. | repeated? | (map repeated? [[1 2 3] [1 2 1]])
Tirar repetidos e manter a ordem | `distinct` é da família, mas devolve uma sequência. | - | (distinct [3 1 3 2 1])
Em ordem | Mantém os valores ordenados. | - | (sorted-set 3 1 2)
Tirar um valor | O contrário de `conj`. | - | (disj #{1 2 3} 2)
Trocar chave por valor | Num mapa sem valores repetidos. | - | (set/map-invert {:a 1, :b 2})
:::

## Por baixo dos panos
Um conjunto é um mapa em que a chave é o próprio valor. Por isso a pergunta “está aqui?” custa o mesmo que achar uma chave: poucos passos, qualquer que seja o tamanho. Num vetor, a mesma pergunta olha item por item.
:::run
(contains? [:a :b] :a)
(contains? [:a :b] 1)
(some #{:a} [:a :b])
:::
Armadilha clássica: em vetor, `contains?` pergunta pela *posição*, não pelo valor. Para procurar um valor num vetor, use `some` com um conjunto.
