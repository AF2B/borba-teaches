# O mapa é o seu tipo de dado
topic: Mapas
> Em vez de criar uma classe para cada coisa, você usa um mapa: pares de chave e valor. Cliente, pedido, configuração, resposta de um serviço: tudo é mapa.

:::scene 290 Mudar um mapa é criar outro
frame old 20 50 200 200 order
text a 120 85 :items 2
text b 120 135 :total 2500
text c 120 195 :customer :white
tag ana 240 268 "Ana" :dark
frame -new 260 50 200 200 o novo
text -d 360 85 :items 3
text -e 360 135 :total 2800
text -f 360 195 :customer :white
arrow x 120,210 120,268 196,268
arrow -y 360,210 360,268 284,268
step Um mapa com três campos | Cliente, itens e total. Cada chave leva a um valor.
step `add-item` cria um mapa novo | Os campos mudados têm valores novos.
  show new d e
step O que não mudou é dividido | O novo aponta para o mesmo `"Ana"`. Nada foi copiado.
  show f y
  . ana :blue
step O antigo continua valendo | Quem usava `order` não percebe nada. Não existe alteração escondida.
  old :white
:::
<<<
:::code order;add-item
:::
---
:::run
(receipt order)
(receipt (add-item order 300))
(receipt order)
:::
>>>

## Ler
A keyword é uma função: ela se procura no mapa.
:::ways
Keyword como função | A forma do dia a dia. | - | (:customer order)
Com valor padrão | Para quando a chave não existe. | - | (:coupon order "none")
Mapa como função | Útil quando a chave não é keyword. | - | ({"a" 1, "b" 2} "b")
Lá dentro | O caminho é um vetor de chaves. | - | (get-in order [:address :city])
Perguntar se existe | Olha a *chave*, não o valor. | - | (contains? order :coupon)
Só algumas chaves | Um mapa menor. | - | (select-keys order [:customer :total])
:::

## Mudar
:::ways
Pôr ou trocar | Uma ou várias chaves. | - | (assoc {:a 1} :b 2 :a 9)
Tirar | O novo mapa não tem a chave. | - | (dissoc {:a 1, :b 2} :a)
Mudar a partir do valor atual | `update` lê, aplica a função e guarda. | add-item | (:items (add-item order 300))
Lá dentro | `assoc-in` e `update-in` recebem o caminho. | move-to | (:address (move-to order "Natal"))
Juntar dois | Na chave repetida, vence o da direita. | - | (merge {:a 1, :b 2} {:b 9})
Montar de pares | De listas separadas ou de pares. | - | (zipmap [:a :b] [1 2])
:::
Nenhuma dessas mudou o `order`. Todas devolveram outro mapa.

## Percorrer
<<<
Um mapa percorrido é uma sequência de pares.
:::run
(map key {:a 1, :b 2})
(vals {:a 1, :b 2})
(update-vals {:a 1, :b 2} inc)
(into {} (filter (fn [[_ v]] (> v 1)) {:a 1, :b 2}))
:::
---
Não conte com a ordem das chaves. Até 8 pares, o mapa costuma manter a ordem em que você escreveu. Acima disso, não.
:::run
(zipmap (range 9) "abcdefghi")
(into (sorted-map) {:b 2, :a 1})
:::
Precisa de ordem? Use `sorted-map`.
>>>

## Por baixo dos panos: achar sem procurar
:::scene 260 `(:total order)` num mapa grande
tag key 75 105 :total :dark
cube hash 210 103 hash | vira número
tag slot 340 105 17 :dark
tag value 430 105 2500 :dark
arrow a 127,105 150,105
arrow b 268,105 316,105
arrow c 364,105 392,105
text t 240 235 não depende do tamanho
step A chave vira um número | A função `hash` transforma `:total` num número, sempre o mesmo.
  hash :blue
step O número diz o lugar | Os bits dele são o caminho numa árvore de 32 galhos, parecida com a do vetor.
  hash :white
  slot :blue
step O valor está lá | Poucos passos, com cem ou com um milhão de chaves.
  slot :dark
  value :green
:::
Mapas de até 8 chaves escritos no código são mais simples ainda: uma fila curta, lida do começo ao fim. Para tão pouco, é mais rápido do que calcular o `hash`.

## Chave com sobrenome
Quando dados de lugares diferentes se misturam, use `:order/id` e `:customer/id`. As duas cabem no mesmo mapa sem se confundir.
:::run
{:order/id 7, :customer/id 42}
#:order{:id 7, :total 2500}
:::
A segunda linha é um atalho de escrita: o sobrenome vai uma vez só, na frente.
