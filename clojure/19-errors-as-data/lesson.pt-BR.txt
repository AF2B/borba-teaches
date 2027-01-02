# A falha também é um dado, com motivo
topic: Erros
> Uma linha inválida num arquivo não é uma surpresa: é um caso esperado. Devolva um mapa que diz se deu certo e, quando não deu, por quê. Exceção fica para o que ninguém esperava.

:::scene 270 `(parse-line {:name "tea" :amount "two"})`
pipe up 0,75 480,75
cube a 130 73 name
cube b 300 73 amount
pipe -down 300,133 300,225 480,225
tag -bad 0 0 :bad-amount :red
text ok 430 30 :ok :green
text err 120 225 o trilho da falha
step O nome passa | `check-name` devolve `{:ok linha}`. O trilho de cima é o do sucesso.
  a :blue
step A quantidade falha | `"two"` não é número. O valor muda de trilho.
  a :white
  b :red
  show down
  . bad >> down
step Ninguém mais roda | O motivo vai direto até o fim, dentro de `:error`.
  ok :ghost
:::
<<<
:::code check-name;check-amount
:::
---
:::code then;parse-line
:::
>>>
:::run
(parse-line {:name "tea", :amount "2"})
(parse-line {:name "tea", :amount "two"})
(parse-line {:name "", :amount "two"})
:::
`then` cabe em uma linha: se já há erro, ele passa adiante sem chamar o próximo passo.

## Um tipo para o problema, não um texto
<<<
:::code explain
:::
---
:::run
(explain {:type :order/blank-name})
(explain {:type :order/bad-amount, :text "two"})
!(explain {:type :order/other})
:::
>>>
Com uma keyword, o programa decide pelo caso: tentar de novo, avisar, ignorar. A frase para a pessoa sai num lugar só. E o `case` sem saída padrão acusa um tipo que ninguém tratou.

## Parar no primeiro ou juntar todos
<<<
Para um formulário, a pessoa quer ver tudo o que está errado de uma vez. Então não encadeie: chame todas as conferências e junte.
:::code all-problems
:::
---
:::run
(all-problems {:name "", :amount "two"})
(all-problems {:name "tea", :amount "2"})
:::
>>>

## Exceção: a falha que interrompe
:::scene 260 O caminho de uma exceção
tag main 240 40 -main :dark
tag report 240 100 report :dark
tag withdraw 240 160 withdraw :dark
arrow a 200,57 200,83
arrow b 200,117 200,143
text -boom 395 160 ex-info :red
text -up 395 100 passa direto :red
text -caught 395 40 catch :green
text t 240 230 cada um chamou o próximo
step Uma função chama outra | Cada uma espera a resposta da de baixo.
step `withdraw` lança | Ela não devolve nada. A execução para ali.
  withdraw :red
  . show boom
step Quem não trata é interrompido | `report` nem fica sabendo o motivo.
  report :ghost
  . show up
step Até alguém pegar | O `catch` decide o que fazer. Se ninguém pegar, o programa termina com a mensagem.
  main :blue
  . show caught
:::
<<<
:::code withdraw
:::
`ex-info` cria uma exceção com um mapa junto. `ex-data` devolve esse mapa.
---
:::run
(withdraw 500 200)
!(withdraw 100 200)
(try
  (withdraw 100 200)
  (catch clojure.lang.ExceptionInfo problem
    (ex-data problem)))
:::
>>>

## Na borda: exceção vira dado
Arquivo, rede e banco lançam exceções do Java. Pegue a específica no lugar mais perto do mundo de fora e devolva um mapa. O resto do programa só conhece dados.
<<<
:::code read-settings
:::
---
:::run
(read-settings "missing.edn")
:::
:::read
try ... catch | Tenta o corpo. Se lançar aquele tipo, roda o `catch`.
finally | Roda sempre, dando certo ou não. Serve para fechar recursos.
:::
>>>

## Qual usar
:::read
nil | Só existe um motivo óbvio para faltar.
{:error ...} | Falha esperada, e alguém precisa saber qual foi.
Exceção | Defeito do programa, ou o mundo de fora falhou.
:::
Nunca escreva um `catch` que pega tudo e devolve `nil`. O erro continua existindo, só que agora ninguém vê.
