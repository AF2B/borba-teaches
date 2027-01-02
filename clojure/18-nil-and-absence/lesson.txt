# A ausência tem nome: `nil`
topic: nil e ausência
> Uma chave que não existe, uma busca sem resultado, um texto que não é número: a resposta é `nil`. Muitas funções aceitam `nil` sem reclamar, e é preciso saber quais não aceitam.

<<<
:::scene 190 Tem preço
caption: `(prices :coffee)` devolve `1250`.
pipe in 0,90 110,90
cube find 170 88 prices
tag -q 0 0 :coffee :white
tag -a 380 90 1250 :blue
step
  q >> in
  . show a
step
step
:::
---
:::scene 190 Não tem
caption: `(prices :tea)` devolve `nil`. O programa segue.
pipe in 0,90 110,90
cube find 170 88 prices
tag -q 0 0 :tea :white
tag -a 380 90 nil :ghost
step
  q >> in
  . show a
step
step
:::
>>>
:::run
(prices :coffee)
(prices :tea)
(parse-long "ten")
(first [])
:::

## Quem aceita e quem não aceita
<<<
Coleção e mapa tratam `nil` como vazio:
:::run
(count nil)
(conj nil 1)
(assoc nil :a 1)
(:city nil)
(map inc nil)
:::
---
Conta e método do Java, não:
:::run
!(+ nil 1)
!(str/upper-case nil)
:::
Essa falha tem nome: `NullPointerException`. É o erro mais comum em produção, e costuma aparecer longe de onde o `nil` nasceu.
>>>

## Encadear sem tropeçar
`some->` é a seta que para no primeiro `nil`.
:::scene 240 `(some-> order :address :city ...)`
cube one 90 100 :address :white
cube two 330 100 :city :white
arrow a 154,100 272,100
arrow b 388,100 406,100
tag -v 210 50 {...} :blue
tag -r 436 100 ? :ghost
text cart 110 205 com endereço
step O primeiro passo tem resposta | O pedido tem endereço.
  show v
step O segundo recebe o valor | `:city` procura dentro do endereço e acha a cidade.
  two :blue
  . show r
  . r = "R" :blue
step Agora um pedido sem endereço | `:address` devolve `nil`. Não há o que entregar.
  cart = sem endereço
  v = nil :red
  two :white
  r = ? :ghost
step O resto nem roda | O resultado de tudo é `nil`. Nenhum `if` foi escrito.
  two :ghost
  . r = nil :red
:::
<<<
:::code city-initial
:::
---
:::run
(city-initial {:address {:city "recife"}})
(city-initial {})
:::
>>>

## O que fazer com a ausência
:::ways
Tratar os dois lados | `if-let` testa e dá nome ao valor. | price-tag | (map price-tag [:coffee :tea])
Um padrão | Só quando ele faz sentido no negócio. | - | (or (prices :tea) 0)
Um padrão na busca | Vale quando a *chave* não existe. | - | (get prices :tea 0)
Começar do zero | `fnil` troca `nil` por um valor antes de chamar. | visit | (-> {} (visit :home) (visit :home))
Fazer algo só se existir | `when-let` não tem o outro lado. | - | (when-let [cents (prices :bread)] (* 2 cents))
Descartar os ausentes | De uma sequência. | - | (remove nil? [1 nil 2])
:::
Cuidado com `or` quando `false` é uma resposta válida: `(or false :padrão)` devolve o padrão. Nesse caso, pergunte com `some?` ou `nil?`.

## “Não existe” não é “existe e vale nil”
Os dois dão a mesma resposta numa busca comum. Quando a diferença importa, peça um valor que ninguém mais usa:
<<<
:::code price-status
:::
---
:::run
(map price-status [:coffee :gift :tea])
(contains? prices :gift)
(contains? prices :tea)
:::
>>>
Os dois-pontos em dobro, `::unknown`, criam uma keyword com o sobrenome deste arquivo. Assim ela não se confunde com nenhum dado.

## Quando `nil` não basta
`nil` diz que faltou, mas não diz *por quê*. Se quem chama precisa do motivo, devolva um mapa com o erro. É o próximo episódio.
