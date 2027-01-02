# A ação vem primeiro
topic: Nomes e funções
> Clojure tem uma regra de escrita só: abre parêntese, a ação, depois os valores. Com ela você soma, dá nome a um valor e cria funções.

<<<
:::scene 230 `(+ 10 2)`
caption: O `+` é uma função como outra qualquer. Por isso vem na frente, sem regra especial.
pipe in 0,100 185,100
pipe out 295,100 480,100
cube plus 240 100 + | função
tag -ten 0 0 10
tag -two 0 0 2
tag -sum 0 0 12 :blue
step
  ten >> in
  . plus = + 10
step
  two >> in
  . plus = + 10 2
step
  plus = +
  sum >> out
:::
---
:::scene 230 `(* (+ 1 2) 4)`
caption: De dentro para fora. Cada parêntese vira o seu valor, até sobrar um só.
tag whole 240 60 (* (+ 1 2) 4) :dark
text who 240 140 quem está dentro?
text -what 240 180 (+ 1 2) vale 3
step
step
  who = o de dentro primeiro
  whole = (* 3 4) :blue
  show what
step
  who = agora o de fora
  what = (* 3 4) vale 12
  whole = 12 :green
step
:::
>>>
:::run
(+ 10 2)
(* (+ 1 2) 4)
(max 3 9 4)
(str "coffee" " " 10)
:::
O terminal interativo se chama REPL: ele lê o que você digita, calcula, mostra e espera de novo. Abra com `clj`. Aqui, `user=>` é o convite para digitar.

## Dar nome a um valor
`def` liga um nome a um valor. Não é uma caixa em que você vai trocando o conteúdo: o 10 continua sendo 10.
<<<
:::code price;total
:::
---
:::read
(def price 10) | Define o nome `price`.
price | Usa o valor. Sem parênteses, porque não é uma chamada.
(price) | Erro: tenta *chamar* o 10, como se fosse função.
:::
>>>
:::run
price
total
!(price)
:::
A última mensagem é a mais comum de quem começa. Traduzindo: “um número não pode ser usado como função”. Quase sempre é um parêntese a mais.

## Criar uma função
<<<
:::scene 240 `(twice 5)`
caption: Chamar é substituir: `(twice 5)` vira `(* 5 2)`, que vira 10.
pipe in 0,58 110,58 110,104 180,104
pipe out 300,104 380,104 380,58 480,58
cube machine 240 102 (* n 2) | twice
tag -input 0 0 5
tag -output 0 0 10 :blue
step
  input >> in
  . machine = (* 5 2)
step
  machine = (* n 2)
  output >> out
step
  input = 8
  input >> in
  . machine = (* 8 2)
step
  machine = (* n 2)
  output = 16
  output >> out
:::
---
:::code twice
:::
:::run
(twice 5)
(twice (twice 5))
(doc twice)
:::
>>>
:::read
defn | Define uma função com nome. É `def` e `fn` juntos.
[number] | Os parâmetros, entre colchetes.
(* number 2) | O corpo. O valor da última expressão é a resposta. Não existe `return`.
:::
A função pode ter uma descrição, que vem logo depois do nome. No arquivo completo, no fim da página, todas têm. `doc` mostra essa descrição no REPL.

## Por baixo dos panos: o nome é um endereço
`def` cria uma *Var*: um objeto que guarda para onde o nome aponta. A função não copia o valor. Ela olha a Var toda vez que roda.
:::scene 260 Redefinir enquanto o programa roda
tag name 75 110 price :dark
cube var 240 108 10 | Var
tag fn 410 70 receipt :dark
arrow a 115,110 182,110
arrow b 356,78 298,92
text -old 410 190 total: 12
step `price` aponta para a Var, e a Var para o 10 | O nome e o valor ficam separados, com a Var no meio.
step `receipt` passa pela Var | Só quando alguém chama a função ela pergunta quanto vale `price`.
  fn :blue
step Você redefine no REPL | A Var passa a apontar para outro valor. A próxima chamada de `receipt` já vê o novo.
  fn :dark
  var = 15 :blue
step Quem já foi calculado não muda | `total` guardou o resultado, 12. Nenhuma conta é refeita sozinha.
  show old
:::
:::run
(receipt)
(def price 15)
(receipt)
total
:::
É por isso que dá para consertar uma função com o programa aberto. No dia a dia, use isso para desenvolver, nunca como jeito de guardar estado.

## Quatro formas de dar nome a um valor
:::ways
Com `def` | O arquivo inteiro enxerga. | price
Com `let` | Só existe dentro dos parênteses do `let`. | area | (area 3 4)
Como parâmetro | Nasce a cada chamada. | twice
Separando as partes | Um vetor vira vários nomes de uma vez. É o episódio 10. | - | (let [[low high] [10 90]] (- high low))
:::

## Seis formas de criar uma função
:::ways
`defn` | A forma do dia a dia. | with-shipping | (with-shipping 10)
Com mais de uma quantidade de parâmetros | Cada quantidade tem o seu corpo. | greet | (greet)
Com quantos parâmetros vierem | O `&` junta o resto numa lista. | sum-all | (sum-all 1 2 3 4)
Sem nome | `fn` serve para usar uma vez. O atalho `#(...)` faz o mesmo, com `%` no lugar do parâmetro. | - | (map #(+ 1 (* % 2)) [1 2 3])
Preenchendo uma parte | `partial` fixa os primeiros valores. | add-three | (add-three 4)
Juntando duas | `comp` liga as máquinas. A da direita roda primeiro. | twice-with-shipping | (twice-with-shipping 10)
:::
