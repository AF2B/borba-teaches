# A afirmação é o tipo, a prova é o valor
topic: Proposições são tipos
> Esta é a ideia central de Lean. Uma afirmação é um tipo. Uma prova é um valor desse tipo. Conferir uma demonstração vira conferir um tipo, o que o compilador já sabe fazer.

:::scene 260 Dois mundos, a mesma regra
text d 120 30 dados
text l 350 30 lógica
tag a 120 90 5 :blue
tag at 120 190 Nat :dark
tag p 350 90 rfl :blue
tag pt 350 190 2 + 2 = 4 :dark
arrow x 120,110 120,170
arrow y 350,110 350,170
text c 235 140 é do tipo
step Um valor e o tipo dele | `5 : Nat`. O compilador confere que combina.
step Uma prova e o que ela afirma | `rfl : 2 + 2 = 4`. A mesma conferência.
  a :dark
  p :green
step Sem prova, não há valor | `2 + 2 = 5` é um tipo legítimo, só que vazio. Ninguém consegue construir um valor dele.
  pt = 2 + 2 = 5 :red
  p = ? :ghost
:::
<<<
:::code statement;two_plus_two
:::
---
:::run
#check statement
#check two_plus_two
#check 2 + 2 = 5
!theorem wrong : 2 + 2 = 5 := rfl
:::
>>>
:::read
Prop | O tipo das afirmações.
theorem nome : afirmação := prova | Igual a `def`: nome, tipo, valor.
rfl | “Os dois lados dão o mesmo resultado ao calcular.” Vem de *reflexividade*.
:::
Escrever a afirmação não quer dizer que ela vale. `statement` é só uma frase. Quem garante é `two_plus_two`.

## “Se p, então q” é uma função
Uma prova de `p → q` transforma uma prova de `p` numa prova de `q`. É a mesma seta das funções.
:::scene 230 Usar uma regra é chamar uma função
pipe in 0,108 185,108
pipe out 295,108 480,108
cube rule 240 106 p → q | rule
tag -fact 0 0 prova de p
tag -result 0 0 prova de q :green
step Uma prova de `p` entra | Um fato que você já tem.
  fact >> in
step Uma prova de `q` sai | A regra foi usada. Essa é a dedução mais antiga da lógica, o *modus ponens*.
  result >> out
:::
<<<
:::code use_rule
:::
---
:::run
#check @use_rule
:::
>>>

## “p e q” é um par
Compare as duas definições. Uma troca dados, a outra demonstra. O corpo é o mesmo.
<<<
:::code swapPair
:::
---
:::code swap_and
:::
:::run
#eval swapPair (1, "one")
#check @swap_and
:::
>>>

## O dicionário
:::read
Afirmação | Tipo
Prova | Valor desse tipo
p → q | Função de provas em provas
p ∧ q | Par
p ∨ q | Um tipo com dois construtores: este lado ou aquele
False | Um tipo sem construtor nenhum
∀ n, ... | Função cujo tipo da resposta depende do `n`
∃ n, ... | Par: o número e a prova sobre ele
:::
Isso se chama *correspondência de Curry-Howard*. Não é uma comparação: em Lean, é assim que a lógica é feita.

## O que muda entre `def` e `theorem`
:::ways
`def` | O conteúdo importa: 5 é diferente de 6. | - | def answer : Nat := 6
`theorem` | Só importa existir uma prova. O corpo fica fechado, e o compilador o apaga. | - | theorem fact : 6 = 6 := rfl
`example` | Uma prova sem nome, para conferir e jogar fora. | - | example : 1 + 1 = 2 := rfl
:::
Quando um exemplo de prova não mostra nada embaixo, é porque Lean aceitou. O silêncio é a resposta boa.
