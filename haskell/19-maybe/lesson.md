# A ausência aparece no tipo
topic: Maybe
> Não existe `null` em Haskell. Se um valor pode faltar, o tipo diz `Maybe`, e o compilador não deixa usar sem conferir.

<<<
:::scene 190 Tem valor
caption: `priceOf "coffee"` devolve `Just 1250`.
pipe in 0,90 110,90
cube find 170 88 priceOf
frame box 300 45 160 90 Maybe Int
tag -q 0 0 "coffee"
tag -a 380 90 Just 1250 :blue
step
  q >> in
  . show a
step
step
:::
---
:::scene 190 Não tem
caption: `priceOf "tea"` devolve `Nothing`. O programa segue.
pipe in 0,90 110,90
cube find 170 88 priceOf
frame box 300 45 160 90 Maybe Int
tag -q 0 0 "tea"
tag -a 380 90 Nothing :ghost
step
  q >> in
  . show a
step
step
:::
>>>
<<<
:::code priceOf;priceTag
:::
---
:::run
priceOf "coffee"
priceOf "tea"
priceTag "tea"
!priceOf "coffee" + 100
:::
>>>
`Maybe` é um tipo comum, como os do episódio 15: `data Maybe a = Nothing | Just a`. Somar 100 não compila porque *talvez* não haja número.

## Encadear passos que podem faltar
`>>=` entrega o valor de dentro à próxima função. Se em algum ponto vier `Nothing`, o resto é pulado.
:::scene 240 `firstOf cart >>= priceOf`
cube one 90 100 firstOf
cube two 330 100 priceOf
arrow a 148,100 272,100
arrow b 388,100 400,100
tag -v 210 50 "bread" :blue
tag -r 436 100 ... :ghost
text cart 100 200 ["bread"]
step O primeiro passo tem resposta | O carrinho tem um item. `firstOf` devolve `Just "bread"`.
  show v
step O segundo recebe o valor aberto | `priceOf` recebe `"bread"`, não `Just "bread"`. O `>>=` abriu a caixa.
  two :blue
  . show r
  . r = 300 :blue
step Agora com o carrinho vazio | `firstOf []` é `Nothing`. Não há o que entregar.
  cart = []
  v = nada :red
  two :white
  r = ... :ghost
step O segundo passo nem roda | O resultado de tudo é `Nothing`. Nenhum `if` foi escrito.
  two :ghost
  . r = nada :red
:::
<<<
:::code firstOf;priceOfFirst
:::
---
:::run
priceOfFirst ["bread", "coffee"]
priceOfFirst ["tea"]
priceOfFirst []
:::
>>>

## O que fazer com um `Maybe`
:::ways
Tratar os dois casos | O `case` obriga a pensar na ausência. | priceTag | priceTag "coffee"
Usar um valor padrão | Só quando o padrão faz sentido no negócio. | - | fromMaybe 0 (priceOf "tea")
Mudar o que está dentro | `fmap` aplica a função se houver valor. | - | fmap (* 2) (priceOf "coffee")
Transformar e descartar as falhas | `mapMaybe` guarda só os que deram certo. | numbers | numbers ["10", "ten", "30"]
Ler um número de um texto | `readMaybe` vem de `Text.Read`. Nunca use `read` em dado de fora: ele derruba o programa. | - | readMaybe "42" :: Maybe Int
:::

## Quando `Maybe` não basta
`Nothing` diz que faltou, mas não diz por quê. Se quem chama precisa do motivo, use `Either`, no próximo episódio.
E não junte vários `Maybe` num registro para representar estados: três campos opcionais formam oito combinações, e quase sempre só duas ou três são válidas. Faça um tipo com casos.
