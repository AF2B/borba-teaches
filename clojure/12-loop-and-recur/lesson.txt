# Repetir é resolver um problema menor
topic: Recursão e loop
> Sem variável que muda, a repetição vem da função que chama a si mesma com uma entrada menor. E `recur` faz isso sem gastar memória.

<<<
:::scene 250 Recursão comum
caption: Uma conta aberta por item, todas à espera do fim.
tag a 240 40 (+ 5 ?) :dark
tag -b 240 90 (+ 3 ?) :dark
tag -c 240 140 (+ 2 ?) :dark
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
:::scene 250 Com `loop` e `recur`
caption: Um lugar só. Os valores trocam a cada volta e nada espera.
text t 120 45 left
text p 360 45 so-far
tag l 120 125 [5 3 2] :dark
tag n 360 125 0 :blue
arrow go 176,125 330,125
step
  l = [3 2]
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
:::code fast-total
:::
>>>
:::run
(total [5 3 2])
(fast-total [5 3 2])
:::

## A receita, sempre igual
:::read
1. Caso base | A menor entrada possível, com resposta direta. Em coleção, quase sempre a vazia.
2. Um passo | Separe um pedaço e repita com o que sobrou.
3. Junte | Combine o pedaço com a resposta do resto.
:::
Confie na chamada menor. Ao escrever `(total (rest numbers))`, suponha que ela já funciona e pense só em como usar a resposta.

## Ler o `loop`
:::read
(loop [left numbers so-far 0] ...) | Um `let` para onde dá para voltar. Os valores são os da primeira volta.
(recur (rest left) (+ so-far ...)) | Volta ao `loop`, com valores novos, na mesma ordem.
Sem `recur` | A volta termina, e o último valor é a resposta.
:::
`recur` também funciona direto numa função, sem `loop`. Aí ele volta para o começo dela.

## Por baixo dos panos: a pilha tem fim
:::scene 260 Cem mil contas abertas
frame stack 60 45 150 190 pilha
text a 135 80 conta 1
text b 135 120 conta 2
text c 135 160 conta 3
text -d 135 205 ...
tag loop 350 120 uma volta só :blue
text u 350 175 recur
step Cada chamada ocupa um lugar na pilha | Ela só sai dali quando a resposta chega.
step Cem mil itens | São cem mil lugares, e a pilha da JVM não tem tudo isso.
  show d
  . stack :red
step `recur` não empilha | O compilador transforma a volta num salto para o começo do laço. A pilha fica do mesmo tamanho.
  stack :ghost
  loop :green
:::
<<<
:::run
!(total (range 100000))
:::
---
:::run
(fast-total (range 100000))
:::
>>>
A JVM não faz esse salto sozinha. Por isso a linguagem tem uma palavra para ele, e o compilador confere se ela está no lugar certo: a *última* coisa a fazer.
:::run
!(defn wrong [n] (+ 1 (recur (dec n))))
:::
Aqui ainda faltaria somar 1 depois da volta, então não é a última coisa. O Clojure recusa, em vez de estourar mais tarde.

## Exemplos
:::ways
Construir uma sequência | O número diminui e o resultado cresce. | countdown | (countdown 3)
Contar passos | Corta o último dígito até sobrar um. | digits | (digits 2026)
:::

## No dia a dia, quase nunca
`map`, `filter` e `reduce` já cobrem a maior parte das repetições, e quem lê entende mais rápido. Use `loop` quando há mais de um valor andando junto, ou quando a parada depende de uma condição diferente.
:::run
(reduce + [5 3 2])
(range 3 -1 -1)
(count (str 2026))
:::
