# Decidir é escolher um valor
topic: Decisões
> Em Haskell, `if` não executa um bloco. Ele *é* um valor: o de um lado ou o do outro. Por isso o `else` é obrigatório.

:::scene 260 A primeira guarda verdadeira vence
pipe line 60,20 60,240
text g1 230 55 total >= 50000 :ghost
text g2 230 105 total >= 20000 :ghost
text g3 230 155 total >= 10000 :ghost
text g4 230 205 otherwise :ghost
tag -r1 420 55 15
tag r2 420 105 10 :ghost
tag -r3 420 155 5
tag n 60 25 25000
step O valor chega | `discountPercent 25000` testa as condições na ordem em que você escreveu.
step 25000 passa de 50000? | Não. Segue para a próxima linha.
  n @ 60 55
  . g1 :red
step 25000 passa de 20000? | Sim. A resposta é 10, e o resto nem é olhado.
  n @ 60 105
  . g2 :green
  . r2 :blue
:::
<<<
:::code discountPercent
:::
---
:::run
discountPercent 25000
discountPercent 100
:::
`otherwise` não é palavra especial: é só um nome para `True`. Sem ele, um valor que não passa em nenhuma linha derruba o programa.
>>>
:::read
if a then b else c | Se `a` é `True`, o valor é `b`. Senão, é `c`. Os dois lados têm o mesmo tipo.
a == b, a /= b | Igual e diferente. Um `=` só define; dois comparam.
a && b, a || b, not a | E, ou, não. O lado direito só é calculado se precisar.
_ -> x | Em `case`, “qualquer outro valor”.
:::

## Por que o `else` é obrigatório
Todo `if` precisa valer alguma coisa. Sem o outro lado, não haveria valor para o caso falso. E os dois lados precisam ter o mesmo tipo, porque o resultado tem um tipo só.
:::run
if 3 > 2 then "yes" else "no"
1 + (if True then 10 else 20)
!if True then 1 else "no"
:::

## Por baixo dos panos: só um lado é calculado
:::scene 230 O caminho não escolhido nunca roda
cube test 90 115 True? | condição
arrow a 150,90 275,60
arrow b 150,140 275,170
tag yes 365 60 "ok" :dark
tag no 365 170 1 `div` 0 :dark
step Dois candidatos | Os dois lados existem como promessa. Um deles é uma conta que falharia.
step A condição escolhe | Deu `True`: o valor é o de cima, e só ele é calculado.
  yes :blue
step O outro é descartado | A divisão por zero nunca acontece. O `&&` funciona igual.
  no :ghost
:::
:::run
if True then "ok" else show (1 `div` (0 :: Int))
False && (1 `div` (0 :: Int) == 1)
:::

## Qual usar
:::ways
`if` | Duas saídas e uma condição simples. | shipping | shipping 12000
Guardas | Três ou mais saídas, ou condições diferentes entre si. | discountPercent
`case` | Um valor só, comparado com várias formas. | dayName | dayName 7
Dentro de outra conta | `if` é valor, então cabe no meio de uma expressão. | receipt | receipt 5000
:::
