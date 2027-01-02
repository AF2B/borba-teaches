# Mostrar que existe é mostrar qual
topic: Existe
> Para provar “existe um número tal que”, apresente o número e a prova. Para usar, abra o pacote e tire os dois de dentro.

:::scene 250 O pacote de um “existe”
frame pack 90 60 300 110 Even 10
tag w 150 120 ? :dark
tag p 300 120 10 = 2 * ? :dark
text n 240 215 ∃ half, 10 = 2 * half
step O que falta | Um número, e a prova de que ele serve.
step Você escolhe o número | Lean não adivinha. Aqui, o 5.
  w = 5 :blue
step E prova sobre ele | `10 = 2 * 5` sai por cálculo.
  p = 10 = 2 * 5 :green
  . n = ⟨5, rfl⟩
:::
<<<
:::code Even;even_ten
:::
---
:::run
example : Even 10 := ⟨5, rfl⟩
!example : Even 10 := ⟨4, rfl⟩
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩
:::
Digite `\ex` para `∃`, e `\<`, `\>` para os colchetes.
>>>

## Usar: abrir o pacote
Se `a` é par, existe um `x` com `a = 2 * x`. Você não sabe qual, mas pode dar nome a ele.
:::scene 270 `even_add`
frame fa 20 40 200 90 Even a
text a1 120 95 a = 2 * x
frame fb 260 40 200 90 Even b
text b1 360 95 b = 2 * y
tag -s 240 175 2 * x + 2 * y :blue
tag -r 240 235 2 * (x + y) :green
arrow -u 120,134 160,154
arrow -v 360,134 320,154
step `obtain` abre os dois | Aparecem `x` e `y`, com as provas sobre eles.
step Junte | Somando, dá `2 * x + 2 * y`.
  show u v
  . show s
step O número do resultado | É `x + y`. A regra da distribuição confirma.
  show r
:::
<<<
:::code even_add
:::
---
:::run
example (a b : Nat) (ha : Even a) (hb : Even b) : Even (a + b) := by
  obtain ⟨x, hx⟩ := ha
  obtain ⟨y, hy⟩ := hb
  trace_state
  exact ⟨x + y, by rw [hx, hy, Nat.mul_add]⟩
:::
>>>

## A ordem das palavras muda tudo
:::read
∀ n, ∃ m, m > n | Para cada número há um maior. *Verdade*: o `m` pode depender do `n`.
∃ m, ∀ n, m > n | Há um número maior que todos. *Falso*: um só `m` teria de servir para todos.
:::
<<<
:::code no_largest
:::
---
:::run
example : ¬ ∃ m : Nat, ∀ n, m > n := by
  intro h
  obtain ⟨m, bigger⟩ := h
  exact absurd (bigger m) (Nat.lt_irrefl m)
:::
A segunda prova usa o próprio `m`: ele teria de ser maior que ele mesmo.
>>>

## Refutar com um contraexemplo
<<<
:::code not_all_small
:::
---
:::run
example : ¬ ∀ n : Nat, n * n ≠ 16 := by
  intro all
  exact all 4 rfl
:::
>>>
Para derrubar um “para todo”, basta *um* caso. Para derrubar um “existe”, é preciso um argumento sobre todos.

## “Existe” não é uma busca
:::scene 220 Dois jeitos de dizer que há um valor
tag a 120 60 ∃ n, p n :dark
tag b 350 60 { n // p n } :dark
text ta 120 130 só afirma
text tb 350 130 entrega
step `∃` é uma afirmação | A prova é apagada ao compilar. Um programa não consegue tirar o número lá de dentro.
  a :blue
step O subtipo é um dado | O número fica, e o programa usa. Episódio 27.
  a :dark
  b :blue
:::
Se o seu programa precisa do valor, devolva o valor junto com a prova, e não um `∃`.
