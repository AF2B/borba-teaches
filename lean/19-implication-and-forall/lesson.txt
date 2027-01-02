# Suponha, use, conclua
topic: Implicação e para todo
> Quase todo teorema tem a forma “para todo `n`, se isto, então aquilo”. As duas partes se provam do mesmo jeito: com `intro`. E se usam do mesmo jeito: chamando.

:::scene 280 `chain`, passo a passo
frame facts 20 50 200 200 o que tenho
text f1 120 90 p → q
text f2 120 130 q → r
text -hp 120 170 hp : p :blue
frame goal 260 50 200 200 o que falta
text g 360 110 p → r
step O começo | Duas regras na mão. Falta provar que `p` leva a `r`.
step `intro hp` | Suponha `p`. A suposição passa para o lado de cá, e falta só `r`.
  show hp
  . g = r
step `apply second` | Para ter `r`, basta ter `q`. O objetivo anda para trás.
  f2 :green
  . g = q
step `apply first` | Para ter `q`, basta ter `p`.
  f1 :green
  . g = p
step `exact hp` | É justamente o que foi suposto. Acabou.
  hp :green
  . g = pronto :green
:::
<<<
:::code chain
:::
---
:::run
example {p q r : Prop} (first : p → q) (second : q → r) : p → r := by
  intro hp
  apply second
  trace_state
  exact first hp
:::
>>>

## A prova é a função
Como implicação é função, dá para escrever a prova direto. As táticas constroem exatamente isto:
<<<
:::code chain'
:::
---
:::run
#print chain
:::
`#print` mostra o que `intro` e `apply` montaram.
>>>
É a composição de funções do episódio 09, com provas no lugar de dados.

## Para todo
:::scene 230 Provar para um `n` qualquer
tag n 80 115 n = ? :blue
cube rule 240 110 0 < n + 1
tag out 400 115 provado :ghost
arrow a 126,115 172,115
arrow b 308,115 340,115
step `intro n` | Pegue um número, sem saber qual. Você não pode escolher um caso cômodo.
step Prove só com o que se sabe | A prova não usou nada de especial sobre `n`.
  rule :blue
step Então vale para todos | Não foram testados infinitos números. Foi feito um argumento só, que serve em qualquer um.
  n = todos :green
  out :green
:::
<<<
:::code next_positive;use_limit
:::
---
:::run
#check next_positive
#check next_positive 41
#check @use_limit
:::
Usar um “para todo” é dar o número: `next_positive 41`, `limit 7`. De novo, chamar função.
>>>

## Passos intermediários
<<<
:::code still_small
:::
---
:::run
example (a b : Nat) (ha : a ≤ 5) (hb : b ≤ a) : b ≤ 10 := by
  have small : b ≤ 5 := Nat.le_trans hb ha
  trace_state
  exact Nat.le_trans small (by decide)
:::
`have` prova um fato no meio do caminho e dá nome a ele. Deixa a prova legível, como variável em programa.
>>>

## As táticas deste episódio
:::ways
`intro` | O objetivo é `p → q` ou `∀ n, ...`. | - | example : 1 = 2 → 1 = 2 := by intro h; exact h
`exact` | Você tem exatamente o que falta. | - | example (p : Prop) (h : p) : p := by exact h
`apply` | Uma regra termina no que falta. Sobra provar as condições dela. | - | example (a b : Nat) (h : a ≤ b) : a ≤ b + 1 := by apply Nat.le_succ_of_le; exact h
`have` | Falta um degrau. | still_small
`assumption` | O fato está na lista, e você não quer dizer o nome. | - | example (p q : Prop) (_ : p) (_ : q) : q := by assumption
:::

## O erro comum: usar a regra ao contrário
De `p → q` e `q` não se conclui `p`. Se chove, a rua molha. A rua molhada não prova que choveu.
:::run
!example (p q : Prop) (rule : p → q) (hq : q) : p := by
  exact rule hq
:::
