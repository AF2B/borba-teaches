# Diga todas as formas possíveis
topic: Tipos indutivos
> `inductive` lista os jeitos de construir um valor. O que não está na lista não existe. `Nat`, `List`, `Bool` e até o “e” da lógica são definidos assim.

:::scene 305 Três jeitos de pagar
frame box 20 50 440 80 Payment
tag a 80 95 cash :dark
tag b 200 95 card 3 :dark
tag c 365 95 voucher ... :dark
cube f 240 205 | describe
arrow -x 80,115 176,180
arrow -y 200,115 220,142
arrow -z 365,115 304,180
step Um valor é um dos três | Nunca dois ao mesmo tempo, nunca nenhum.
step Cada um traz os seus dados | `cash` não tem nada. `card` tem parcelas. `voucher` tem código e valor.
  b :blue
  c :blue
step Quem usa trata todos | Uma linha por construtor. Esquecer um é erro.
  show x y z
  . f :green
:::
<<<
:::code Payment
:::
---
:::code Payment.describe
:::
:::run
#eval Payment.cash.describe
#eval (Payment.card 3).describe
#eval Payment.voucher "ABC" 500
:::
>>>

## Só nomes, sem dados
<<<
:::code Size;Size.price
:::
---
:::run
#eval Size.medium.price
#eval Size.small = Size.large
#eval (.large : Size)
!def wrong : Size := .huge
:::
>>>
`deriving DecidableEq` ensina Lean a decidir se dois valores são iguais, e dá direito a usar `=` no `if`.

## Um tipo dentro dele mesmo
Uma expressão é um número, ou uma conta entre duas expressões menores.
:::scene 290 `2 + 3 * 4`
tag plus 200 50 +
tag two 100 130 2 :dark
tag star 300 130 *
tag three 220 215 3 :dark
tag four 380 215 4 :dark
arrow a 182,70 118,110
arrow b 218,70 282,110
arrow c 285,150 235,195
arrow d 315,150 365,195
text r 100 260 eval
step A árvore guarda a forma | O `*` está mais fundo, por isso é feito antes.
step As folhas já são números | `number 3` vale 3.
  three :blue
  four :blue
  two :blue
step De baixo para cima | 3 vezes 4 dá 12. Depois, 2 mais 12.
  star = 12 :blue
  . plus = 14 :green
  . r = eval: 14
:::
<<<
:::code Expr;Expr.eval
:::
---
:::code sample
:::
:::run
#eval sample.eval
#eval sample
:::
>>>
A recursão segue a forma do tipo. Cada chamada recebe uma parte menor, então Lean aceita sem prova extra.

## `Nat` e `List` não têm nada de especial
:::run
#print Nat
#print List
#print Bool
:::

## O que o núcleo recusa
Um tipo não pode aparecer como *argumento* de uma função dentro dele mesmo:
:::run
!inductive Bad where
  | make (f : Bad → Nat)
:::
Se pudesse, daria para escrever uma função sem fim sem usar recursão, e com ela provar um absurdo. A mensagem fala em ocorrência “não positiva”: é esse o nome da regra.

## Por baixo dos panos: construtores e uma regra
:::scene 230 O que `inductive` cria
cube ind 95 115 | inductive
tag a 330 50 o tipo :dark
tag b 330 115 construtores :dark
tag c 330 180 recursor :dark
arrow x 153,100 275,60
arrow y 153,115 232,115
arrow z 153,130 264,172
step O tipo | Um nome novo, que antes não existia.
  a :blue
step As formas de construir | Uma função por linha.
  b :blue
step A forma de usar | O recursor diz: para responder sobre qualquer valor, responda para cada construtor. `match` e recursão viram ele. A *indução*, do episódio 24, também.
  c :green
:::
