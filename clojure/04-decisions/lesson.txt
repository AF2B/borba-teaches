# Só `nil` e `false` dizem não
topic: Decisões
> `if` não executa um bloco: ele vale um dos dois lados. E a pergunta é simples: tudo é verdadeiro, menos `nil` e `false`.

:::scene 250 Quem passa no `if`?
frame yes 250 45 210 170 verdadeiro
tag a 80 50 0 :dark
tag b 80 100 "" :dark
tag c 80 150 [] :dark
tag d 80 200 nil :dark
tag -e 170 200 false :dark
step Zero passa | Em outras linguagens, 0 é falso. Aqui é um número como os outros.
  a @ 355 75
  a :blue
step Texto vazio passa | Ele existe. Para saber se está vazio, pergunte isso.
  b @ 355 120
  b :blue
step Coleção vazia também | O costume é perguntar com `seq`, que devolve `nil` quando não há itens.
  c @ 355 165
  c :blue
step Só dois ficam de fora | `nil` e `false`. Mais ninguém.
  show e
  d :red
  . e :red
:::
:::run
(map #(if % :yes :no) [0 "" [] nil false])
(if (seq []) "has items" "empty")
:::

## Escolher entre dois
<<<
:::code shipping
:::
---
:::run
(shipping 5000)
(shipping 12000)
(+ 5000 (shipping 5000))
:::
>>>
:::read
(if pergunta a b) | Vale `a` quando a pergunta passa, senão `b`.
(= a b) | Igual. `not=` é diferente.
(and a b) (or a b) (not a) | E, ou, não.
:::
Como `if` é um valor, ele cabe no meio de uma conta. Sem o segundo lado, o valor é `nil`.

## Escolher entre várias
:::scene 260 `(discount-percent 25000)`
pipe slide 60,45 60,235
tag v 60 45 25000
text a 240 65 >= 50000 :ghost
text b 240 115 >= 20000 :ghost
text c 240 165 >= 10000 :ghost
text d 240 215 :else :ghost
tag -r 420 115 10 :blue
step O valor chega | `cond` testa as perguntas na ordem em que você escreveu.
step 25000 passa de 50000? | Não. Segue para a próxima linha.
  a :red
  v @ 60 65
step 25000 passa de 20000? | Sim. A resposta é 10, e o resto nem é olhado.
  v @ 60 115
  b :green
  . show r
:::
<<<
:::code discount-percent
:::
---
:::run
(map discount-percent [100 10000 25000 90000])
:::
`:else` não é palavra especial. É uma keyword, e toda keyword passa no teste. Sem ela, quem não cai em nenhuma linha recebe `nil`.
>>>

## Por baixo dos panos: só um lado roda
:::scene 230 O caminho não escolhido nunca é calculado
cube choose 100 110 if | true
tag ok 330 70 "ok" :dark
tag boom 350 170 (/ 1 0) :dark
arrow a 160,90 296,74
arrow b 160,130 282,162
step Dois candidatos | Os dois lados estão escritos. Um deles falharia.
step A pergunta escolhe | Deu verdadeiro: só o lado de cima é calculado.
  ok :blue
step O outro é ignorado | A divisão por zero nunca acontece.
  boom :ghost
  b :ghost
:::
Uma função calcula todos os argumentos *antes* de rodar. Por isso `if` não pode ser função: é uma das poucas formas especiais da linguagem. `and`, `or`, `when` e `cond` são construídos em cima dele.
:::run
(if true "ok" (/ 1 0))
(and false (/ 1 0))
(or nil 0 5)
(and 1 2 3)
:::
Veja as duas últimas: `or` devolve o *primeiro que passa*, e `and` devolve o último valor. Não são só `true` e `false`.

## Qual usar
:::ways
`if` | Dois valores possíveis. | shipping
`when` | Um lado só. Do contrário, `nil`. | warning | (map warning [3 50])
`cond` | Perguntas diferentes entre si. | discount-percent
`case` | Um valor comparado com opções fixas. | day-kind | (day-kind :sunday)
`or` | Um valor padrão para quando falta. | display-name | (display-name {:name "Ana"})
:::
## `case` sem saída padrão
Quando a lista de opções é fechada, não escreva um valor padrão. Se alguém inventar uma opção nova, o erro aparece na hora, com o nome dela.
:::run
!(day-kind :holiday)
:::
