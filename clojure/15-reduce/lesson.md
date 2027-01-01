# Muitos viram um
topic: reduce
> Somar, achar o maior, contar, montar um mapa: é sempre a mesma caminhada, com um resultado parcial na mão. `reduce` é essa caminhada pronta.

:::scene 260 `(reduce + 0 [5 3 2])`
text t 240 30 acumulador
tag acc 240 75 0 :blue
tag a 130 180 5 :dark
tag b 240 180 3 :dark
tag c 350 180 2 :dark
text p 240 235 valor inicial
step Um começo e a coleção | O 0 é a resposta para a coleção vazia.
step 0 + 5 | O acumulador encontra o primeiro item.
  a :blue
  . acc = 5
  . a :ghost
  p = (+ 0 5)
step 5 + 3 | O resultado parcial segue para o próximo.
  b :blue
  . acc = 8
  . b :ghost
  p = (+ 5 3)
step 8 + 2 | Acabou. O acumulador é a resposta.
  c :blue
  . acc = 10 :green
  . c :ghost
  p = (+ 8 2)
:::
:::read
(reduce passo inicial itens) | `passo` recebe o acumulador e o item, e devolve o novo acumulador.
(reduce passo itens) | Sem inicial: o primeiro item é o começo.
(reductions passo inicial itens) | O mesmo, mas mostra cada parcial.
:::
:::run
(reduce + 0 [5 3 2])
(reductions + 0 [5 3 2])
(reduce + [])
!(reduce max [])
:::
Prefira dar o valor inicial. Sem ele e sem itens, `reduce` chama a função sem argumento nenhum. `(+)` vale 0, mas `(max)` não existe.

## O acumulador pode ser qualquer coisa
<<<
Um mapa que vai sendo preenchido:
:::code total-by-product
:::
---
:::run
(total-by-product sales)
:::
`(fnil + 0)` é um `+` que trata `nil` como 0. Na primeira venda de um produto ainda não há total.
>>>
:::scene 270 O mapa cresce a cada venda
tag sale 95 60 coffee 1250 :dark
cube step 260 105 update
text acc 240 230 {}
arrow a 180,60 202,80
step Começa vazio | O valor inicial é `{}`.
step Primeira venda | Não havia café, então 0 mais 1250.
  step :blue
  . acc = {:coffee 1250} :blue
step Outro produto | Uma chave nova.
  sale = bread 300
  . acc = {:coffee 1250, :bread 300}
step Café de novo | Agora havia 1250. Soma 990.
  sale = coffee 990
  . acc = {:coffee 2240, :bread 300} :green
:::

## Outros usos
:::ways
Achar o maior | A função pronta serve de passo. | highest | (highest [3 9 4])
Duas respostas numa caminhada | O acumulador é um mapa com as duas. | sum-and-count | (sum-and-count [10 20 30])
Parar cedo | `reduced` encerra na hora. | first-negative | (first-negative [4 -2 7 -9])
Percorrer um mapa | `reduce-kv` entrega chave e valor. | - | (reduce-kv (fn [all k v] (assoc all v k)) {} {:a 1, :b 2})
:::

## Já existe pronto?
Muitas reduções comuns têm nome. O nome conta a intenção melhor do que um `reduce`.
:::run
(apply + [5 3 2])
(into {} [[:a 1] [:b 2]])
(frequencies "banana")
(merge-with + {:a 1} {:a 5, :b 2})
:::
<<<
## Por baixo dos panos
`reduce` não pede item por item a uma sequência quando não precisa. Ele avisa a coleção, e ela mesma anda pelos próprios blocos. Por isso costuma ser a forma mais rápida de percorrer um vetor.
---
## Qual usar
:::read
map | Um item vira outro item.
filter | Alguns ficam.
reduce | Todos viram uma resposta.
loop | Nenhum dos três serve.
:::
>>>
