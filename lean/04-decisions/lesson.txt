# A condição pode ser uma afirmação
topic: Decisões
> O `if` de Lean aceita `true` ou `false`, como toda linguagem. Mas aceita também uma *afirmação*, como `total ≥ 10000`, desde que exista um jeito de decidir se ela vale.

:::scene 250 Da afirmação à escolha
tag p 100 60 total ≥ 100 :dark
cube d 260 125 | Decidable
tag -yes 410 60 então :green
tag -no 410 190 senão :ghost
arrow a 100,80 196,112
arrow b 318,105 372,72
arrow c 318,145 372,180
step Uma afirmação | `total ≥ 100` não é `true` nem `false`. É uma frase que pode ter prova.
step Um jeito de decidir | Para comparar números, Lean tem um procedimento que sempre responde. Isso se chama `Decidable`.
  d :blue
  p :blue
step O `if` usa a resposta | Vale: segue por um lado. Não vale: segue pelo outro.
  show yes
  . show no
:::
<<<
:::code shipping;discountPercent
:::
---
:::run
#eval shipping 12000
#eval discountPercent 25000
#check 3 ≥ 2
#eval 3 ≥ 2
:::
`#check` mostra a afirmação. `#eval` decide e mostra a resposta.
>>>

## Dois mundos: `Bool` e `Prop`
:::read
Bool | Um valor calculado: `true` ou `false`. Usa `==`, `&&`, `||`, `!`.
Prop | Uma afirmação. Usa `=`, `∧`, `∨`, `¬`, `≤`. Pode ter prova.
decide p | Passa de uma afirmação decidível para `Bool`.
:::
:::run
#check 2 == 3
#check 2 = 3
#eval 2 == 3 || 1 < 5
#eval decide (2 = 3)
:::
Nem toda afirmação é decidível. “Este programa para com qualquer entrada” é uma frase legítima, mas não há procedimento geral que responda. O `if` recusa quando não sabe decidir:
:::run
!#eval if ∀ n : Nat, n + 0 = n then "yes" else "no"
:::

## `match`: comparar formas
<<<
:::code dayName
:::
---
:::run
#eval dayName 7
#eval dayName 2
!example (b : Bool) : Nat :=
  match b with
  | true => 1
:::
Faltar um caso é *erro*, não aviso. Uma função sem resposta quebraria a lógica.
>>>

## Guardar a prova do que foi testado
Com um nome antes da condição, cada lado do `if` ganha uma prova do que se sabe ali.
<<<
:::code share
:::
---
:::run
#eval share 100 4
#eval share 100 0
example (people : Nat) : Nat :=
  if h : people > 0 then
    have : people ≠ 0 := by omega
    people
  else 0
:::
>>>
`h` é um valor do tipo `people > 0`. Aqui ele ainda é pouco usado, por isso o `_h`, com sublinhado. No episódio 27, provas como essa viram argumentos de função.

## Por baixo dos panos
:::scene 200 O que sobra ao compilar
tag a 110 60 if h : n > 0 :dark
tag b 360 60 n > 0 :blue
tag -c 110 140 prova h :ghost
text -t 360 140 custo zero
arrow x 196,60 316,60
step O teste vira uma comparação | Uma instrução da máquina, como em qualquer linguagem.
step A prova é apagada | Ela existe para o núcleo conferir. No programa pronto, não ocupa memória nem tempo.
  show c
  . show t
:::
