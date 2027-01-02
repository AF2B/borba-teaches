# Um nome, um corpo para cada caso
topic: Multimétodos
> Dinheiro, cartão e transferência são pagamentos diferentes, com dados diferentes. Um multimétodo tem um nome só, e o próprio dado diz qual corpo deve rodar.

:::scene 290 `(describe {:kind :card ...})`
tag in 75 120 pagamento :dark
cube ask 215 118 :kind | qual é?
tag a 395 50 :cash :dark
tag b 395 120 :card :dark
tag c 395 190 :transfer :dark
arrow w 142,120 156,120
arrow x 274,95 344,60
arrow y 274,120 344,120
arrow z 274,145 330,180
text t 240 260 um mapa com :kind :white
step Chega um mapa | Ele é só dado. Não tem métodos, nem classe.
step A função de escolha roda primeiro | Aqui é a keyword `:kind`. A resposta dela é `:card`.
  ask :blue
  t = a resposta é :card :white
step O corpo certo é chamado | Com o mapa inteiro. Cada corpo pega os campos que conhece.
  ask :white
  b :blue
  t = "Visa in 3x"
:::
<<<
:::code describe;(defmethod describe :cash;(defmethod describe :card;(defmethod describe :transfer
:::
---
:::run
(describe {:kind :cash})
(describe {:kind :card, :brand "Visa", :installments 3})
(describe {:kind :transfer, :bank "Acme Bank"})
:::
:::read
defmulti | O nome e a função que escolhe.
defmethod | Um corpo para uma das respostas.
:::
>>>

## Dá para acrescentar de fora
Um `case` é fechado: para um caso novo, você edita a função. Um multimétodo é aberto: outro arquivo pode trazer o caso dele, sem tocar no original.
:::run
!(describe {:kind :crypto, :coin "ADA"})
(defmethod describe :crypto [{:keys [coin]}] (str "paid with " coin))
(describe {:kind :crypto, :coin "ADA"})
:::
Sem corpo para o caso, a chamada falha e diz qual foi a resposta que ninguém atende.

## Escolher por mais de uma coisa
A função de escolha é comum: pode olhar dois campos, calcular, devolver um vetor.
<<<
:::code shipping;(defmethod shipping [:local :small];(defmethod shipping [:local :big];(defmethod shipping :default
:::
---
:::run
(shipping {:region :local, :cents 2500})
(shipping {:region :local, :cents 25000})
!(shipping {:region :moon, :cents 2500})
:::
`:default` atende quem não tem corpo. Use para dar uma mensagem melhor, não para inventar uma resposta.
>>>

## Esqueci algum?
O compilador não confere se todos os casos têm corpo. Um teste confere. `methods` devolve o mapa com os que existem:
<<<
:::code payment-kinds;kinds-without-description
:::
---
:::run
(kinds-without-description)
(sort (keys (methods describe)))
:::
>>>
Uma lista fechada de casos, definida num lugar só, mais um teste que exige corpo para todos: é assim que se garante em Clojure o que outras linguagens conferem na compilação.

## Por baixo dos panos
:::scene 220 Uma tabela que cresce
frame table 150 45 300 120 tabela do describe
text a 235 75 :cash -> f1
text b 235 105 :card -> f2
text -c 250 140 :crypto -> f4
tag call 75 105 :card :blue
arrow go 131,105 147,105
text t 240 195 a escolha é guardada
step Cada `defmethod` põe uma linha | O nome do multimétodo aponta para essa tabela.
step A chamada procura a resposta | Depois da primeira vez, o caminho fica guardado e a busca é curta.
  b :green
step Um corpo novo é uma linha nova | Por isso funciona com o programa já rodando.
  b :white
  call = :crypto :blue
  . show c
:::

## Qual usar
:::read
case | A lista de casos é fechada e cabe numa função.
defmulti | Cada caso tem bastante código, ou outros arquivos trazem casos novos.
defprotocol | A escolha é só pelo *tipo* do valor, e são várias funções juntas. Próximo episódio.
:::
