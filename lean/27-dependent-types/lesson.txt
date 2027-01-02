# O tipo que conhece o valor
topic: Tipos dependentes
> `List Nat` não diz o tamanho. Em Lean, o tipo pode dizer: uma lista de *exatamente* 2 itens, um número *menor que 10*, um número *par*. O que não cabe no tipo não compila.

:::scene 270 Três jeitos de pegar o primeiro item
tag a 90 60 lista vazia :dark
cube f 240 140 | firstOf
tag -o1 398 70 Option :blue
tag -o2 398 140 erro! :red
tag -o3 398 210 exige prova :green
step O problema | Não existe primeiro item numa lista vazia.
step Devolver `Option` | A dúvida passa para quem recebe. É o jeito mais comum.
  show o1
step Quebrar o programa | O pior dos três: descobre-se em produção.
  show o2
step Exigir uma prova | Quem chama mostra que a lista não é vazia. A dúvida some *antes* de rodar.
  show o3
  . a :ghost
:::
<<<
:::code firstOf
:::
---
:::run
#eval firstOf [7, 8] (by decide)
!#eval firstOf [] (by decide)
:::
O `match` não tem o caso `[]`. Lean vê que ele contradiz `notEmpty` e não o cobra.
>>>

## Um valor com a prova junto: subtipo
<<<
:::code EvenNumber;eight;EvenNumber.add
:::
---
:::run
#eval eight.val
#eval (eight.add eight).val
!example : EvenNumber := ⟨7, by decide⟩
#check eight.property
:::
>>>
:::read
{ n : Nat // n % 2 = 0 } | Os naturais que cumprem a condição. São *duas* barras.
.val | O número.
.property | A prova sobre ele.
Fin 10 | O mesmo, pronto na biblioteca: naturais menores que 10.
:::
`EvenNumber.add` só compila porque a prova de que par mais par é par está ali.

## A lista que sabe o tamanho
:::scene 280 `Vect α n`
tag t0 85 60 Vect α 0 :dark
tag t1 240 60 Vect α 1 :dark
tag t2 400 60 Vect α 2 :dark
tag a 85 150 nil :blue
tag -b 240 150 cons :blue
tag -c 400 150 cons :blue
arrow -x 111,150 202,150
arrow -y 278,150 362,150
text n 240 235 head aceita n + 1
step `nil` tem tamanho 0 | Está escrito no tipo dele.
step Cada `cons` soma 1 | O tipo muda junto com o valor.
  show x
  . show b
  . show y
  . show c
step `head` só aceita `n + 1` | `Vect α 0` não tem essa forma. Pedir o primeiro de uma lista vazia é erro de tipo.
  t0 :red
  t1 :green
  t2 :green
:::
<<<
:::code Vect;Vect.head
:::
---
:::code Vect.zip
:::
:::run
#eval names.head
!#eval (Vect.nil : Vect Nat 0).head
#eval (names.zip prices).toList
:::
>>>
Em Clojure, `(map vector a b)` corta a lista maior em silêncio. Aqui, tamanhos diferentes não compilam, e nenhum item some.

## A função cujo tipo depende do argumento
:::run
#check @Vect.head
#check @firstOf
def Answer : Bool → Type
  | true => Nat
  | false => String
def answer : (yes : Bool) → Answer yes
  | true => (42 : Nat)
  | false => "none"
#eval (answer true : Nat)
#eval (answer false : String)
:::
A resposta é `Nat` ou `String` conforme o valor que entrou. É o mesmo `∀` das provas: *para todo* `yes`, um resultado do tipo correspondente.

## Quando usar
:::ways
`Option` | O valor vem de fora e pode não servir. | - | #eval [7, 8][5]?
Prova como argumento | Quem chama já sabe que serve. | firstOf
Subtipo ou `Fin` | A garantia viaja com o valor. | eight | #eval (3 : Fin 5)
Tamanho no tipo | Várias coisas precisam ter o mesmo tamanho. | - | #eval (#v[1, 2, 3] : Vector Nat 3).toList
:::
Quanto mais o tipo diz, mais você precisa provar a cada mudança. Comece com `Option` e provas *separadas* da função. Ponha a garantia no tipo quando o erro que ela evita for real. Para tamanho fixo, use o `Vector` da biblioteca, que por dentro é um array.
