# Invente o tipo que o problema pede
topic: Tipos com casos
> `data` cria um tipo novo listando todos os valores possíveis. O que não está na lista não existe, e o compilador cobra que você trate cada caso.

:::scene 270 Um pagamento é *uma* destas três coisas
cube type 90 130 Payment
tag cash 340 50 Cash :dark
tag card 330 130 Card "Visa" 3 :dark
tag bank 350 210 Transfer "X" :dark
arrow a 148,105 308,55
arrow b 150,130 242,130
arrow c 148,155 260,205
step Três construtores | Cada um é um jeito de criar um `Payment`. Um valor usa exatamente um deles.
step Cada caso leva os seus dados | `Cash` não leva nada. `Card` leva bandeira e parcelas. `Transfer` leva o banco.
  card :blue
step Não existe mistura | Não há como ter “dinheiro com 3 parcelas”. O estado inválido nem se escreve.
  card :dark
  cash :green
:::
<<<
:::code Payment;describe
:::
---
:::run
describe (Card "Visa" 3)
:type Card
map describe [Cash, Transfer "Acme Bank"]
!describe (Card "Visa")
:::
>>>
Construtor é uma função: `Card` recebe uma `String` e um `Int` e devolve um `Payment`. No `case`, ele faz o caminho inverso e devolve as partes.

## Casos sem dados: a lista fechada de opções
<<<
:::code Status
:::
---
:::run
[minBound .. maxBound] :: [Status]
Pending < Shipped
succ Pending
Paid == Paid
:::
>>>
:::read
data Status = ... | O nome do tipo, depois os casos separados por barra.
deriving (...) | Pede ao compilador que escreva funções óbvias para você.
Show, Eq | Virar texto, comparar igualdade.
Ord, Enum, Bounded | Ordem, sequência, primeiro e último. A ordem é a que você escreveu.
:::

## Mudou o tipo? O compilador mostra onde mexer
Imagine um estado novo, `Cancelled`. Todo `case` que lista os estados passa a ter um buraco, e o aviso aponta cada um.
:::run
:set -Wall -Werror=incomplete-patterns
data Light = Red | Yellow | Green
!go light = case light of { Red -> False; Green -> True }
:set -w
:::
Por isso, *não use `_`* em tipo seu. O `_` engole o caso novo em silêncio.

## Por que não usar `Bool` ou texto
:::scene 230 O texto aceita qualquer coisa
frame s 20 50 200 150 String
frame t 260 50 200 150 Status
text a 120 85 "paid"
text b 120 125 "Paid "
text c 120 165 "pago" :red
text d 360 85 Pending
text e 360 125 Paid
text f 360 165 Shipped
step Texto não tem limite | Um espaço a mais, uma letra maiúscula, outra língua: tudo compila.
  b :red
step O tipo próprio tem três valores | Erro de digitação vira erro de compilação.
  d :green
  e :green
  f :green
:::

## Por baixo dos panos
Um caso sem dados, como `Paid`, existe uma vez só no programa inteiro. Usá-lo é usar um endereço, sem gastar memória. Um caso com dados, como `Card "Visa" 3`, é um objeto: um cabeçalho que diz qual caso é, e um endereço para cada parte. O `case` lê o cabeçalho e pula para a linha certa.
