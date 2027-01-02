# Um contrato que Lean preenche sozinho
topic: Classes de tipos
> Uma classe diz o que um tipo precisa oferecer. A instância cumpre. E quem procura a instância certa é o compilador, inclusive montando uma a partir de outras.

:::scene 290 Quem descreve `[1, 2]`?
tag need 240 40 List Nat :blue
cube list 130 145 List α
cube nat 350 145 Nat
arrow -a 210,60 160,82
arrow -b 188,145 292,145
text note 240 250 procurando...
step Falta uma instância | `label [1, 2]` precisa de `Describe (List Nat)`.
step Existe uma regra para listas | Ela serve para `List α`, *se* houver uma para `α`.
  show a
  . list :blue
  . note = e para Nat?
step Existe uma para `Nat` | As duas se encaixam e formam a que faltava. Você não escreveu nada.
  show b
  . nat :green
  . note = instância montada
:::
<<<
:::code Describe
:::
:::code instance : Describe Nat;instance {α : Type} [Describe α] : Describe (List α)
:::
---
:::code label
:::
:::run
#eval label true
#eval label [1, 2]
#eval label [[true], [false, true]]
#eval Describe.shout false
!#eval label 'a'
:::
>>>
:::read
class ... where | O contrato: nomes e tipos do que é exigido.
instance : Describe Nat | Como `Nat` cumpre.
[Describe α] | Colchetes: argumento que Lean procura entre as instâncias.
shout ... := ... | Um item com resposta padrão. A instância pode não falar dele.
:::

## Três tipos de parênteses
:::scene 220 Quem fornece cada argumento
tag a 80 60 (x : α) :blue
tag b 240 60 {α : Type} :dark
tag c 400 60 [Add α] :dark
text ra 80 130 você
text -rb 240 130 dedução
text -rc 400 130 busca
step Parênteses | Quem chama escreve.
step Chaves | Lean deduz pelos outros argumentos.
  b :blue
  . show rb
step Colchetes | Lean procura uma instância registrada.
  c :blue
  . show rc
:::

## Os símbolos também são classes
O `+` funciona no seu tipo quando existe `Add`. O número escrito, quando existe `OfNat`.
<<<
:::code Cents;instance : Add Cents;instance {n : Nat} : OfNat Cents n
:::
---
:::run
#eval ({ amount := 1250 } + 50 : Cents)
!#eval (3 : Cents) * 2
:::
>>>

## As classes que você mais vai usar
:::ways
`ToString` | Texto para pessoas. Usada em `s!"..."`. | - | #eval toString [1, 2]
`Repr` | Texto que imita o código. Usada por `#eval`. | - | #eval repr "a"
`BEq` | O `==`, que responde `Bool`. | - | #eval [1, 2] == [1, 2]
`DecidableEq` | Decide o `=`, e a resposta vem com prova. | - | #eval decide ("a" = "b")
`Inhabited` | Um valor padrão do tipo. | - | #eval (default : Nat)
`LT` e `LE` | O `<` e o `≤`. | largest | #eval largest 3 8
:::
`deriving` escreve várias delas por você.

## Por baixo dos panos
Uma classe é uma `structure`, e a instância é um valor dela. O que chega em `label` é esse valor, como argumento comum:
:::run
#check @label
#synth Describe (List Nat)
#print Add
:::
`#synth` mostra o que a busca encontrou. É o comando para quando a mensagem diz que falta uma instância.
