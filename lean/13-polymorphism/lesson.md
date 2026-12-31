# O tipo é mais um argumento
topic: Polimorfismo
> No Haskell, `a` é uma variável de tipo escondida. Em Lean ela aparece: o tipo é passado como qualquer argumento. As chaves dizem “descubra sozinho”.

:::scene 260 Quem preenche o tipo
cube id 240 120 | identity
tag t 60 75 Nat :blue
tag v 60 165 5 :blue
tag -out 410 120 5 : Nat :green
arrow a 90,80 182,105
arrow b 84,160 182,135
arrow c 298,120 350,120
step Dois argumentos | O primeiro é um tipo. O segundo é um valor *daquele* tipo.
step O segundo depende do primeiro | Se o primeiro for `Nat`, o segundo tem de ser `Nat`.
  id :blue
  . show out
step Lean deduz o primeiro | O 5 já diz qual é o tipo. Com chaves, você nem escreve.
  t = _ :ghost
:::
<<<
:::code identity;swap
:::
---
:::run
#eval identity Nat 5
#eval identity _ "five"
#eval swap (1, "one")
#eval swap (true, 'z')
:::
>>>
:::read
(α : Type) | Argumento comum. Quem chama escreve.
{α : Type} | Argumento *implícito*. Lean descobre pelo resto.
@swap | Mostra tudo: nenhum argumento fica escondido.
swap (α := Nat) | Escolhe um implícito pelo nome.
α, β | Letras gregas, por costume. Digite `\a` e `\b`.
:::
:::run
#check identity
#check @swap
#eval swap (α := Nat) (1, "one")
:::

## Tipos com buraco
<<<
:::code Box;Box.map
:::
---
:::run
#check Box
#check Box Nat
#eval priceBox
#eval priceBox.map toString
:::
`Box` sozinho não é um tipo. É uma função de tipo para tipo. O Haskell usa outra linguagem para isso, os *kinds*. Em Lean é a mesma de sempre.
>>>

## Uma função para todos os tipos
:::scene 230 O que `swap` pode fazer
frame pair 30 65 180 90 entrada
tag a 75 115 1 :blue
tag b 155 115 "um" :green
frame out 270 65 180 90 saída
tag -b2 325 115 "um" :green
tag -a2 405 115 1 :blue
arrow go 214,110 266,110
text n 240 195 α e β podem ser qualquer coisa
step Ela não sabe o que tem | Pode ser número, texto, função.
step Então só pode mudar de lugar | Sem saber o tipo, não dá para somar nem comparar. O tipo quase escreve a função.
  show b2
  . show a2
:::
Quando é preciso *saber algo* sobre o tipo, Lean avisa:
:::run
!def biggest {α : Type} (one other : α) : α :=
  if one > other then one else other
:::
Falta dizer que `α` tem ordem. É para isso que servem as classes, no próximo episódio.

## Mais formas de generalizar
:::ways
Sobre valores | Qualquer tipo de item. | copies | #eval copies 'a' 3
Implícito automático | Uma letra solta vira argumento implícito. | - | example (x : α) : List α := [x]
Sobre funções | Dois tipos, uma regra entre eles. | - | #check @List.map
:::

## `Type u`: por que há letras nos tipos
:::run
#check @id
#check List
:::
O `u` é o andar da escada do episódio 02. `List` funciona em qualquer andar: lista de números, e também lista de tipos. No seu código, `Type` basta quase sempre.
