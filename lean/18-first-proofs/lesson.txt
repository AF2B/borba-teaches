# Conversar com o objetivo
topic: As primeiras provas
> Escrever a prova inteira de uma vez é difícil. Com `by`, você dá um passo, Lean mostra o que falta, e você dá o próximo. Cada passo se chama *tática*.

:::scene 270 O painel do editor
frame panel 60 40 360 170 o que falta provar
text g1 240 90 ⊢ double 3 = 6
text -g2 240 90 ⊢ 6 = 6
text -ok 240 150 sem objetivos :green
text n 240 240 theorem ... := by
step Lean mostra o objetivo | O sinal `⊢` marca o que falta provar. Antes dele ficam os fatos que você tem.
step A tática muda o objetivo | `rfl` calcula os dois lados.
  n = rfl
  hide g1
  . show g2
step Acabou quando não falta nada | Os dois lados são iguais. A prova está completa.
  show ok
  . g2 :ghost
:::
<<<
:::code double_three;double_three'
:::
---
:::run
example : double 3 = 6 := by
  trace_state
  rfl
!example : double 3 = 7 := by
  rfl
:::
`trace_state` imprime o objetivo naquele ponto. No VS Code, o painel *Lean InfoView* mostra o mesmo conforme o cursor anda.
>>>

## `rfl`: provar calculando
Funciona quando os dois lados viram a mesma coisa só abrindo definições.
<<<
:::code add_zero_right
:::
---
:::run
example (n : Nat) : n + 0 = n := rfl
!example (n : Nat) : 0 + n = n := rfl
:::
>>>
:::scene 240 Por que um passa e o outro não
tag a 120 70 n + 0 :blue
tag b 360 70 0 + n :blue
tag -c 120 180 n :green
tag -d 360 180 parou :red
arrow -x 120,90 120,160
arrow -y 360,90 360,160
step A soma olha o segundo número | A definição de `+` tem dois casos: somar zero e somar um sucessor.
step O segundo é zero | O primeiro caso se aplica na hora, para qualquer `n`.
  show x
  . show c
step O segundo é `n` | Não se sabe se `n` é zero ou não. O cálculo trava. A afirmação é verdadeira, mas pede outro argumento: indução, no episódio 24.
  show y
  . show d
:::
Repare: `add_zero_right` vale para *todos* os números, não para alguns testados. Lean calculou com a letra `n`.

## `decide`: provar testando todos os casos
<<<
:::code small_doubles
:::
---
:::run
example : ∀ n : Fin 10, double n.val < 20 := by decide
!example : ∀ n : Fin 10, double n.val < 15 := by decide
!example : ∀ n : Nat, double n ≥ n := by decide
:::
`Fin 10` são os números de 0 a 9. Dá para testar todos. Com `Nat` não dá, e Lean diz que não sabe decidir.
>>>

## Usar o que já foi provado
<<<
:::code double_comm
:::
---
:::run
example (a b : Nat) : double (a + b) = double (b + a) := by
  unfold double
  trace_state
  rw [Nat.add_comm a b]
:::
>>>
:::read
unfold double | Troca `double` pela definição dela.
Nat.add_comm a b | Um teorema pronto: `a + b = b + a`.
rw [...] | Reescreve o objetivo usando uma igualdade. Episódio 21.
:::

## Que tática usar
:::ways
`rfl` | Os dois lados calculam para o mesmo valor. | - | example : 2 * 3 = 6 := by rfl
`decide` | Afirmação com resposta calculável, sem letras livres. | - | example : 17 % 5 ≠ 3 := by decide
`exact` | Você já tem a prova na mão. | - | example (h : 2 < 3) : 2 < 3 := by exact h
`exact?` | Você não sabe o nome do teorema. Lean procura. | - | example (a b : Nat) : a + b = b + a := by exact?
:::
Quando `exact?` acha, ele mostra a linha pronta. Troque a pergunta pela resposta antes de guardar o arquivo.
