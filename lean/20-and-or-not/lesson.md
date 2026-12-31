# Montar e desmontar afirmações
topic: E, ou, não
> Cada palavra da lógica tem dois lados: como *provar* e como *usar*. Decorar essa tabela pequena resolve boa parte das provas do dia a dia.

:::read
p ∧ q | *Provar*: `constructor`, e prova cada lado. *Usar*: `h.1` e `h.2`. Digite `\and`.
p ∨ q | *Provar*: escolha um lado, `Or.inl` ou `Or.inr`. *Usar*: `cases`, e responda para os dois. Digite `\or`.
¬p | *Provar*: suponha `p` e chegue a um absurdo. *Usar*: dê a ela uma prova de `p`. Digite `\not`.
p ↔ q | *Provar*: as duas direções. *Usar*: `h.mp` e `h.mpr`. Digite `\iff`.
:::

## E: as duas partes
:::scene 260 `swap_and`
frame have 20 60 200 100 tenho
text h 120 115 p ∧ q
frame -g1 260 30 200 80 falta 1
text -t1 360 80 q
frame -g2 260 140 200 80 falta 2
text -t2 360 190 p
text g 360 115 q ∧ p
step Uma prova de `p ∧ q` | Ela traz as duas provas juntas.
step `constructor` divide o objetivo | Agora são duas metas, e cada uma tem o seu bloco, marcado com `·`.
  hide g
  . show g1 t1 g2 t2
step Cada uma sai de um lado | `both.2` prova `q`. `both.1` prova `p`.
  t1 = both.2 :green
  . t2 = both.1 :green
:::
<<<
:::code swap_and
:::
---
:::run
example (p q : Prop) (both : p ∧ q) : q ∧ p := by
  constructor
  trace_state
  · exact both.2
  · exact both.1
:::
>>>

## Ou: um dos lados, sem saber qual
:::scene 260 `swap_or`
tag h 85 120 p ∨ q :dark
tag -a 220 60 hp : p :blue
tag -b 220 180 hq : q :blue
tag -c 385 60 Or.inr hp :green
tag -d 385 180 Or.inl hq :green
arrow -x 115,100 166,72
arrow -y 115,140 166,168
arrow -z 274,60 310,60
arrow -w 274,180 310,180
step Alguém garante um dos dois | Mas não diz qual. Você precisa estar pronto para ambos.
step `cases` abre os casos | Em cada um, você ganha o fato correspondente.
  show x y
  . show a b
step Responda nos dois | Se veio `p`, prove o lado direito de `q ∨ p`. Se veio `q`, o esquerdo.
  show z w
  . show c d
:::
<<<
:::code swap_or
:::
---
:::run
example : 2 = 3 ∨ 2 < 3 := by
  right
  decide
!example (p q : Prop) (either : p ∨ q) : p := by
  cases either with
  | inl hp => exact hp
:::
>>>
É o `match` sobre um tipo de dois construtores. Por isso faltar um caso é erro.

## Não: chegar ao absurdo
`¬p` é uma abreviação de `p → False`. E `False` é o tipo sem nenhum valor. Provar `¬p` é mostrar que `p` levaria ao impossível.
<<<
:::code contrapositive;no_contradiction
:::
---
:::run
example : ¬(2 = 3) := by decide
example (p : Prop) (h : False) : p := h.elim
example (p q : Prop) (hp : p) (no : ¬p) : q := absurd hp no
:::
De um absurdo sai qualquer coisa. Por isso um sistema com *uma* contradição não serve para nada: tudo teria prova.
>>>

## Se e somente se
<<<
:::code and_comm_iff
:::
---
:::run
example (a b : Nat) (h : a = b ↔ b = a) (same : a = b) : b = a := h.mp same
example (a : Nat) : a = 0 ↔ a < 1 := by
  constructor
  · intro h; omega
  · intro h; omega
:::
>>>

## Todo enunciado é verdadeiro ou falso?
Na lógica clássica, sim. Mas saber que um dos dois vale não diz *qual*. Lean registra quando você usa essa regra.
<<<
:::code double_negation
:::
---
:::run
#print axioms swap_or
#print axioms double_negation
:::
>>>
:::scene 200 `by_cases hp : p`
tag q 85 100 p vale? :dark
tag a 260 50 hp : p :green
tag b 260 150 hp : ¬p :red
text c 400 50 pronto
text -d 400 150 absurdo
arrow x 147,85 202,62
arrow y 147,115 194,138
step Dois casos | Ou `p` vale, ou não vale. Você trata os dois.
step No segundo, há contradição | Tenho `¬p` e tenho `¬¬p`. Os dois juntos são impossíveis, então esse caso não acontece.
  show d
:::
`by_cases` usa a regra clássica quando `p` é qualquer afirmação. É aceito em matemática e em verificação de programas. A lista de axiomas só deixa à vista em que você se apoiou, como o episódio 29 explica.
