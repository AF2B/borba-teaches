# O valor sabe o próprio tipo
topic: Valores e tipos
> Você não escreve tipos em Clojure. Cada valor carrega o seu, e a conferência acontece quando a função usa o valor.

:::scene 260 `add-tax` confere na hora de usar
pipe in 0,104 175,104
pipe out 305,104 480,104
cube check 240 102 (+ p 5) | add-tax
tag -good 0 0 100
tag -reply 0 0 105 :blue
tag -bad 0 0 "100" :red
text -no 240 235 ClassCastException :red
step Entra um número | 100 é um `Long`. A função não perguntou nada: só vai usar.
  good >> in
step O `+` aceita | Quem confere o tipo é a soma, no momento de somar.
  reply >> out
step Entra um texto | Nada impede a chamada. O texto entra.
  bad >> in
step O erro aparece quando roda | `+` não sabe somar texto. Sem compilador para avisar antes, quem protege são os testes e a conferência na entrada.
  check :red
  . show no
:::
<<<
:::code add-tax
:::
---
:::run
(add-tax 100)
!(add-tax "100")
:::
>>>
Leia a mensagem de trás para a frente: um `String` chegou onde se esperava um `Number`.

## Os valores básicos
:::ways
Inteiro | Um `Long`, de 64 bits. | - | (type 42)
Número com vírgula | Um `Double`, aproximado. | - | (type 0.5)
Fração exata | Um `Ratio`. Dividir inteiros dá isto. | - | (type 1/3)
Texto | Aspas duplas. É o `String` do Java. | - | (type "Recife")
Caractere | Uma barra invertida na frente. | - | (type \A)
Verdadeiro e falso | `true` e `false`. | - | (type true)
Nada | `nil` é a ausência de valor. É o `null` do Java. | - | (type nil)
Keyword | Um nome que vale ele mesmo. Começa com dois-pontos. | - | (type :paid)
Símbolo | Um nome que aponta para outra coisa. O apóstrofo impede de olhar para onde. | - | (type 'price)
:::

## Keyword: a peça que você mais vai usar
Ela serve de nome de campo, de estado e de opção. Com uma barra, ganha sobrenome: `:order/shipped` não se confunde com `:email/shipped`.
:::scene 240 Uma keyword existe uma vez só
tag a 90 50 :paid :dark
tag b 90 110 :paid :dark
tag one 370 80 :paid :blue
arrow x 132,55 322,72
arrow y 132,105 322,88
tag c 90 200 "paid" :dark
tag d 370 200 "paid" :dark
text -same 240 200 iguais
step Dois lugares, o mesmo objeto | Toda vez que `:paid` aparece no programa, é o mesmo endereço na memória.
step Comparar é comparar endereços | Por isso keyword é rápida como chave de mapa.
  a :blue
  . b :blue
step Texto pode ter várias cópias | Dois textos iguais podem morar em lugares diferentes. Para saber se são iguais, é preciso olhar as letras.
  show same
:::
:::run
(identical? :paid :paid)
(identical? "paid" (str "pa" "id"))
(= "paid" (str "pa" "id"))
:::
:::read
= | “Têm o mesmo valor?” É a pergunta certa quase sempre.
identical? | “São o mesmo objeto na memória?” Raro no dia a dia.
== | “São o mesmo número, mesmo com tipos diferentes?”
:::
:::run
(= 1 1.0)
(== 1 1.0)
(= [1 2] '(1 2))
:::

## Perguntar o tipo
Função que responde sim ou não termina com `?`. É só costume, mas todo mundo segue.
<<<
:::code kind
:::
---
:::run
(map kind [nil 42 "oi" :paid [1 2]])
(int? 42)
(some? nil)
(string? :paid)
:::
>>>

## O que isso muda na prática
:::read
Ganha | Uma função serve para muitos tipos sem declaração nenhuma.
Ganha | O REPL mostra o valor de verdade a qualquer momento.
Paga | O erro de tipo só aparece quando a linha roda.
Compensa | Testes, e conferência dos dados que vêm de fora. São os episódios 20 e 29.
:::
