# Leve o resultado com você
topic: Acumuladores
> A recursão simples deixa contas abertas para depois. Com um acumulador, cada passo já entrega a conta pronta ao próximo, e a memória fica parada.

<<<
:::scene 250 Sem acumulador
caption: Uma conta aberta por item, todas à espera do fim.
tag a 240 40 5 + ? :dark
tag -b 240 90 3 + ? :dark
tag -c 240 140 2 + ? :dark
tag -d 240 190 0 :blue
step
  show b
step
  show c
  . show d
step
  hide d
  c = 2 :blue
  . hide c
  . b = 5 :blue
step
  hide b
  a = 10 :blue
:::
---
:::scene 250 Com acumulador
caption: Um lugar só. O valor muda a cada passo e nada espera.
text t 120 45 falta somar
text p 360 45 parcial
tag l 120 125 [5,3,2] :dark
tag n 360 125 0 :blue
arrow go 180,125 330,125
step
  l = [3,2]
  n = 5
step
  l = [2]
  n = 8
step
  l = []
  n = 10
step
:::
>>>
<<<
:::code total
:::
---
:::code fastTotal
:::
>>>
`go` é um nome comum para a função auxiliar que leva o acumulador. Quando a chamada recursiva é a *última* coisa feita, não sobra nada para esperar. Isso se chama recursão de cauda.

## O ponto de exclamação
Haskell adia contas. Sem o `!`, o acumulador vira uma promessa que cresce: `((0 + 5) + 3) + 2`. O `!partial` pede: calcule agora, antes de seguir.
:::scene 240 A promessa que cresce
tag lazy 240 60 0 :dark
text a 240 25 sem !
text b 240 135 com !
tag strict 240 170 0 :blue
step Começo | Os dois partem do zero.
step Primeiro item | Sem `!`, fica anotado “zero mais cinco”. Com `!`, a soma já foi feita.
  lazy = 0 + 5
  strict = 5
step Segundo item | A anotação cresce. O número continua sendo um número.
  lazy = (0 + 5) + 3
  strict = 8
step Um milhão de itens depois | De um lado, uma anotação gigante na memória. Do outro, um `Int`.
  lazy = ((0 + 5) + 3) + 2
  strict = 10
:::

## O número, medido
Soma de um milhão de `Int`, no GHC 9.12.4, com `+RTS -s`:
:::read
total, sem otimização | 67 MiB de memória no processo.
acumulador sem !, sem otimização | 94 MiB. Pior do que a recursão simples.
acumulador com !, sem otimização | 6 MiB.
acumulador sem !, com -O | 9 MiB. O compilador percebeu que podia calcular logo.
:::
O otimizador costuma salvar, mas não promete. Quando o acumulador é um número, escreva o `!`.

## Outros usos
:::ways
Mais de um acumulador | Uma caminhada só responde duas perguntas. | sumAndCount | sumAndCount [10, 20, 30]
Acumular uma lista | Pôr na frente é barato, mas inverte a ordem. É assim que se inverte uma lista. | backwards | backwards "abc"
:::
:::read
foldl' | A função pronta para este padrão. Aparece no episódio 11.
:::
