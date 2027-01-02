# Trocar iguais por iguais
topic: Igualdade
> Se `a = b`, então onde há `a` pode-se escrever `b`. A tática `rw` faz essa troca, e `calc` escreve as contas em sequência, como no caderno.

:::scene 260 `swap_last`
tag goal 240 60 a + b + c :blue
text rule 240 130 quero: a + c + b
text -last 240 210 iguais dos dois lados :green
step O lado esquerdo do objetivo | A soma é feita da esquerda: `(a + b) + c`.
step `Nat.add_assoc` | Muda os parênteses.
  goal = a + (b + c)
  rule = (x + y) + z = x + (y + z)
step `Nat.add_comm b c` | Troca a ordem dos dois de dentro.
  goal = a + (c + b)
  rule = b + c = c + b
step `← Nat.add_assoc` | A mesma regra, lida da direita para a esquerda. Devolve os parênteses.
  goal = a + c + b :green
  rule = x + (y + z) = (x + y) + z
  . show last
:::
<<<
:::code swap_last;same_total
:::
---
:::run
example (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc]
  trace_state
  rw [Nat.add_comm b c]
  rw [← Nat.add_assoc]
:::
Depois de cada troca, `rw` tenta fechar com `rfl`. Por isso a última linha não precisa de mais nada.
>>>
:::read
rw [h] | Troca o lado esquerdo de `h` pelo direito, em todo lugar onde aparece.
rw [← h] | Ao contrário. Digite `\l`.
rw [h] at k | Troca dentro do fato `k`, e não no objetivo.
rw [h1, h2] | Uma troca depois da outra.
:::

## Quando não encontra
:::run
!example (a b : Nat) (h : a = 5) : b + 1 = 6 := by
  rw [h]
:::
A mensagem diz que o padrão não está no objetivo. Leia o objetivo e compare com o lado esquerdo da regra: quase sempre falta um passo antes.

## Contas à vista com `calc`
<<<
:::code double_sum
:::
---
:::read
_ | O resultado da linha anterior.
:= ... | Por que esta linha segue da outra.
:::
Para quem lê depois, `calc` é melhor do que cinco `rw` seguidos: cada estado aparece escrito.
>>>

## Três sinais parecidos
:::scene 230 `=`, `==` e `:=`
tag a 80 60 := :dark
tag b 240 60 = :dark
tag c 400 60 == :dark
text ta 80 140 dá nome
text tb 240 140 afirma
text tc 400 140 calcula
step `:=` define | De agora em diante, este nome vale isto.
  a :blue
step `=` afirma | É uma `Prop`. Pode ter prova ou não.
  a :dark
  b :blue
step `==` pergunta | Roda e responde `true` ou `false`.
  b :dark
  c :blue
:::
:::run
#check 2 + 2 = 4
#check 2 + 2 == 4
:::

## Funções iguais
<<<
:::code same_function
:::
---
:::run
example (f g : Nat → Nat) (h : ∀ n, f n = g n) : f = g := by
  funext n
  trace_state
  exact h n
:::
Duas funções são iguais quando concordam em todo valor. O jeito de calcular pode ser diferente. É o que permite trocar uma versão lenta por uma rápida.
>>>

## Outras formas
:::ways
Virar | `h.symm` troca os lados. | - | example (a b : Nat) (h : a = b) : b = a := h.symm
Encadear | De `a = b` e `b = c`, sai `a = c`. | - | example (a b c : Nat) (h : a = b) (k : b = c) : a = c := h.trans k
Aplicar dos dois lados | A mesma função em iguais dá iguais. | - | example (a b : Nat) (h : a = b) : a + 7 = b + 7 := congrArg (· + 7) h
Sumir com a letra | `subst` troca a variável em tudo. | - | example (a b : Nat) (h : a = b) : a * a = b * b := by subst h; rfl
Conta comum | `omega` resolve contas lineares. Episódio 26. | - | example (a b c : Nat) : a + b + c = c + b + a := by omega
:::
