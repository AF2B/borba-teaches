# Desenhe o dado e pegue as partes
topic: Desestruturação
> Em vez de receber um mapa e ir buscar campo por campo, você escreve a forma dele no lugar do parâmetro. Os nomes já chegam prontos.

:::scene 290 `[{:keys [id total]}]`
frame map 20 50 190 190 order
text a 110 85 :id 7
text b 115 135 :total 2500
text c 110 185 :address :white
tag -id 340 85 id = 7 :blue
tag -total 340 135 total = 2500 :blue
arrow -x 148,85 284,85
arrow -y 184,135 250,135
text t 240 265 a função recebe o mapa
step Chega um mapa inteiro | Com mais campos do que a função precisa.
step `:keys` lista o que interessa | Cada nome procura a keyword igual a ele.
  show x y
  t = :keys [id total]
step Os nomes já existem no corpo | `id` vale 7 e `total` vale 2500. Ninguém escreveu `(:id order)`.
  show id total
step O resto é ignorado | Campo a mais não atrapalha. Por isso dá para acrescentar dados sem quebrar quem já usa.
  c :ghost
:::
<<<
:::code summary
:::
---
:::run
(summary order)
(summary {:id 8, :total 300, :extra true})
(summary {:id 9})
:::
>>>
Na última, faltou `:total`. Não é erro: o nome recebe `nil`, e `str` mostra nada. Quando a falta importa, confira na entrada.

## Vetor: pela posição
<<<
:::code distance
:::
---
:::run
(distance [0 0] [3 4])
(let [[a _ c] [1 2 3]] [a c])
(let [[a b] [1]] [a b])
:::
>>>
O `_` é o nome de costume para “não vou usar”. Posição que não existe também vira `nil`.
<<<
:::code first-and-others
:::
---
:::run
(first-and-others [1 2 3])
(first-and-others [])
:::
>>>

## Mapa: todas as opções
:::ways
Mesmo nome da chave | O uso comum. | summary
Outro nome | O nome novo vem na frente, a chave depois. | - | (let [{n :total} order] n)
Dentro de outro mapa, com valor padrão | O desenho pode ter desenhos dentro. `:or` cobre a falta. | shipping-label | (shipping-label order)
O mapa inteiro também | `:as` dá nome ao todo. | - | (let [{:keys [id] :as all} order] [id (count all)])
Opções com nome na chamada | O `&` junta os pares num mapa. | resize | (resize "cat.png" :width 200)
Chave com sobrenome | O sobrenome vai na keyword. | - | (let [{:order/keys [id]} #:order{:id 7}] id)
:::

O `:or` só vale quando a chave *não existe*. Se ela existe e vale `nil`, o nome recebe `nil`.

## Onde funciona
Em todo lugar que dá nome a um valor: parâmetros de `defn` e `fn`, `let`, `loop`, `for` e `doseq`.
:::run
(for [[item amount] (:items order)] (str amount "x " item))
(map (fn [[k v]] [v k]) {:a 1, :b 2})
:::

## Três parâmetros ou mais? Use um mapa
:::scene 230 Qual é qual?
tag call 240 50 (send "a" "b" "c") :dark
text q 240 100 quem é o remetente?
tag -one 240 145 (send {:from "a" :to "b"}) :blue
text -ok 240 195 cada valor diz o que é :green
step Três textos seguidos | Trocar dois de lugar passa em silêncio, e o erro aparece longe.
  q :red
step Um mapa com nomes | A ordem deixa de importar, e quem lê a chamada entende.
  show one
  . show ok
:::

## Por baixo dos panos: é o `let` de sempre
Não existe mágica quando o programa roda. Antes disso, o compilador troca o desenho por buscas comuns.
:::run
(destructure '[[a b] point])
:::
O nome estranho com números é inventado na hora, para não bater com os seus. O `nth` com `nil` no fim explica por que posição que falta não é erro.
