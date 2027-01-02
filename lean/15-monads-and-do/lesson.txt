# O `do` que parece imperativo
topic: Functor, Monad e do
> O `do` de Lean parece uma linguagem imperativa: tem variável que muda, `for`, `return` no meio. Continua puro. É só escrita, e o compilador traduz para funções.

:::scene 250 `twoWithdrawals 800`
cube one 95 110 - 700
cube two 300 110 - 200
arrow a 153,110 242,110
arrow b 358,110 408,110
tag start 95 25 800 :blue
tag -mid 198 60 100 :blue
tag end 435 110 ? :dark
step O primeiro saque cabe | 800 menos 700 deixa 100.
  one :blue
  . show mid
step O segundo não cabe | Pedir 200 de 100 dá `none`.
  two :red
step Quem para é a ligação | O `>>=` de `Option` não chama o próximo passo quando recebe `none`.
  end = - :red
:::
<<<
:::code withdraw;twoWithdrawals
:::
---
:::code twoWithdrawals'
:::
:::run
#eval twoWithdrawals 1000
#eval twoWithdrawals 800
example : twoWithdrawals = twoWithdrawals' := rfl
:::
>>>
A última linha é uma *prova* de que as duas são a mesma função. Lean calcula os dois lados e vê que coincidem. Não é um teste com alguns valores: vale para todo saldo.

## Do mais simples ao mais forte
:::read
f <$> x | Functor: muda o conteúdo. O mesmo que `x.map f` em `Option`.
f <$> x <*> y | Applicative: junta dois resultados que não dependem um do outro.
x >>= f | Monad: o próximo passo depende do valor anterior.
:::
:::run
#eval (· + 1) <$> some 4
#eval (· + ·) <$> some 2 <*> some 3
#eval some 5 >>= fun n => if n > 3 then some (n * 2) else none
:::

## Variável que muda, sem nada mudar
<<<
:::code sumPositive
:::
---
:::run
#eval sumPositive [3, -1, 4]
:::
`Id.run` diz que não há efeito nenhum: entra uma lista, sai um número.
>>>
:::scene 250 O que `let mut` vira
tag a 70 60 3 :dark
tag b 240 60 -1 :dark
tag c 410 60 4 :dark
tag t0 70 170 0
tag -t1 200 170 3 :blue
tag -t2 310 170 3 :blue
tag -t3 420 170 7 :green
arrow -x 94,170 176,170
arrow -y 224,170 286,170
arrow -z 334,170 396,170
step Cada volta recebe o total | O `for` vira uma dobra. O total é o acumulador.
step O 3 entra na soma | Nasce um total novo. O antigo só deixa de ser usado.
  a :blue
  show x
  . show t1
step O -1 não passa no `if` | O total segue igual.
  b :ghost
  show y
  . show t2
step O 4 entra | Não houve escrita em variável, só valores passando adiante.
  c :blue
  show z
  . show t3
:::
:::ways
Sair do laço com resposta | `return` termina a função, não só o laço. | firstAbove | #eval firstAbove 10 [4, 12, 30]
:::
Para percorrer números, `[0:n]` vai de 0 até n - 1:
:::run
#eval Id.run do
  let mut sum := 0
  for i in [0:5] do
    sum := sum + i
  return sum
:::

## Estado escondido
<<<
:::code ticket;numbered
:::
---
:::run
#eval (numbered ["ana", "bia"]).run 1
#check numbered
:::
`StateM Nat` parece uma variável que muda, mas é uma função: recebe a conta e devolve a resposta com a conta nova.
>>>

## As leis, agora com prova
Todo monad promete três leis. Em outras linguagens, elas ficam na confiança. Aqui dá para demonstrar. Duas delas:
:::run
example (n : Nat) (f : Nat → Option Nat) : (some n >>= f) = f n := rfl
example (x : Option Nat) : (x >>= some) = x := by cases x <;> rfl
:::
A primeira sai por cálculo. A segunda precisa olhar os dois casos de `x`. É o assunto da segunda metade da série.
