# Um dominó prova infinitos casos
topic: Indução
> Para provar algo sobre todo número natural, bastam duas coisas: vale para o zero, e, se vale para um, vale para o seguinte. É recursão, só que o resultado é uma prova.

:::scene 250 Como o dominó chega a qualquer número
tag a 60 100 0 :dark
tag b 160 100 1 :dark
tag c 260 100 2 :dark
tag d 360 100 3 :dark
text e 435 100 ...
arrow -x 82,100 136,100
arrow -y 182,100 236,100
arrow -z 282,100 336,100
text n 240 200 falta provar todos
step O primeiro | Prove para o zero. Em geral, sai por cálculo.
  a :green
  . n = vale para 0
step O passo | Prove: *se* vale para `n`, vale para `n + 1`. Uma prova só, com `n` qualquer.
  show x y z
  . n = de cada um para o próximo
step O resto cai sozinho | Vale para 0, então para 1, então para 2. Não sobra número de fora.
  b :green
  . c :green
  . d :green
  . n = vale para todos :green
:::
<<<
:::code zero_add_left
:::
---
:::run
example (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    trace_state
    rw [← Nat.add_assoc, ih]
:::
Em `succ`, o fato `ih` é a *hipótese de indução*: o que já se sabe sobre o `n` anterior.
>>>
Este é o teorema que travou no episódio 18. O cálculo parava porque `n` era uma letra. A indução separa os dois casos, e em cada um o cálculo anda.

## A soma de 1 até n
Somar um por um dá trabalho. Há uma fórmula, e aqui está a prova de que ela está certa. Sem divisão: o dobro da soma é `n * (n + 1)`.
:::scene 280 Por que a fórmula funciona: `n = 3`
tag a1 100 50 1 :blue
tag a2 100 95 2 :blue
tag a3 100 140 3 :blue
tag -b1 170 50 3 :green
tag -b2 170 95 2 :green
tag -b3 170 140 1 :green
text -s1 300 50 = 4
text -s2 300 95 = 4
text -s3 300 140 = 4
text n 240 230 1 + 2 + 3
step A soma que queremos | Três parcelas.
step A mesma soma ao contrário | Lado a lado, cada linha dá o mesmo total.
  show b1 b2 b3
  . show s1 s2 s3
step Três linhas de 4 | O dobro da soma é 3 vezes 4. A soma é 6.
  n = 2 * soma = 3 * 4 :green
:::
<<<
:::code sumTo
:::
:::run
#eval sumTo 100
#eval 100 * 101 / 2
:::
---
:::code two_mul_sumTo
:::
>>>
O desenho convence. A prova por indução cobre todos os casos, e Lean confere cada linha do `calc`.

## Indução é recursão
<<<
:::code zero_add_left'
:::
---
:::run
#check @Nat.rec
:::
Sem tática: uma função recursiva que devolve provas. A chamada `zero_add_left' n` é a hipótese de indução. E precisa terminar, pela mesma razão do episódio 08: senão uma prova poderia se apoiar em si mesma.
>>>

## Se a prova travar
:::read
O ih não encaixa | Compare o `ih` com o objetivo. Falta um `rw` para deixar os dois com a mesma forma.
O ih fala de outro valor | Alguma letra deveria variar. Use `induction n generalizing k`. Episódio 25.
O passo parece falso | Talvez o enunciado seja falso. Teste com `#eval` em casos pequenos antes de insistir.
O passo é verdade, mas não sai | Prove algo *mais forte*. O `ih` também fica mais forte.
:::
:::run
!example (n : Nat) : sumTo n = n * n := by
  induction n with
  | zero => rfl
  | succ n ih => simp [sumTo, ih]
#eval (List.range 4).map fun n => (sumTo n, n * n)
:::
Aqui o enunciado era falso, e o teste mostra logo: para `n = 2`, a soma é 3 e não 4.
