# O programa e a prova de que ele está certo
topic: Provar um programa
> Uma fila rápida usa duas listas, e é fácil errar nela. Aqui, a versão rápida é comparada com uma versão óbvia, e Lean garante que as duas sempre concordam.

:::scene 300 Duas listas fazem uma fila
frame q 20 45 440 108 como é guardado
text t1 110 85 front
text t2 350 85 back
tag a 110 125 [1, 2] :dark
tag b 350 125 [4, 3] :dark
frame m 20 198 440 74 o modelo: toList
tag l 240 235 [1, 2, 3, 4] :blue
step Quem entra vai para a frente de `back` | É barato, mas a lista fica de trás para a frente.
step O modelo é a fila de verdade | `front`, depois `back` ao contrário. Lento, e fácil de entender.
  l :green
step Entra o 5 | Em `back`, uma célula na frente. No modelo, um item no fim.
  b = [5, 4, 3] :blue
  . l = [1, 2, 3, 4, 5]
step Sai o 1 | Em `front`, o primeiro. No modelo, também.
  a = [2] :blue
  . l = [2, 3, 4, 5]
:::
<<<
:::code Queue;empty
:::
:::code enqueue;dequeue?
:::
---
:::code toList
:::
:::run
#eval ((Queue.empty.enqueue 1).enqueue 2).toList
#eval (((Queue.empty.enqueue 1).enqueue 2).dequeue?).map (·.1)
:::
>>>

## O que quer dizer “certo”?
Antes de provar, é preciso escrever. A especificação tem três frases, todas sobre o modelo:
:::read
Entrar | É ir para o fim da lista.
Sair | É tirar o primeiro, e os outros ficam na mesma ordem.
Responder none | Só quando a lista é vazia.
:::
:::scene 250 A prova fecha o quadrado
tag q1 110 60 fila :dark
tag q2 370 60 fila nova :dark
tag m1 110 180 lista :blue
tag m2 370 180 lista nova :blue
arrow a 142,60 304,60
arrow b 110,80 110,160
arrow c 370,80 370,160
arrow d 154,180 296,180
text t 226 35 rápido
text u 226 215 óbvio
step Por cima | Usa a operação rápida, depois olha a lista.
  a :blue
  c :blue
step Por baixo | Olha a lista antes, depois usa a operação óbvia.
  a :white
  c :white
  b :green
  d :green
step Os dois caminhos chegam ao mesmo lugar | É isso que o teorema diz, para qualquer fila e qualquer item.
  a :green
  c :green
  m2 :green
:::

## As provas
<<<
:::code toList_enqueue
:::
:::code dequeue?_eq_none
:::
---
:::code toList_dequeue?
:::
>>>
:::read
unfold dequeue? at left | Abre a definição no fato `left`.
split at left | Um caso para cada linha do `match`.
<;> | Faz a tática seguinte em todos os casos.
obtain ⟨rfl, rfl⟩ | Abre o par de igualdades e já substitui.
simp_all [toList] | Simplifica tudo com tudo.
:::
Quem usa a fila não precisa mais ler o código dela. Basta pensar na lista.

## Um erro que a prova pega
E se `dequeue?` esquecesse de inverter `back`? Para uma fila com um item em `back`, um teste passaria. A prova, não:
:::run
def wrongDequeue? (queue : Queue Nat) : Option Nat := (queue.front ++ queue.back).head?
#eval wrongDequeue? { front := [], back := [7] }
!example (queue : Queue Nat) : wrongDequeue? queue = queue.toList.head? := by
  simp [wrongDequeue?, Queue.toList]
#eval (wrongDequeue? { front := [], back := [2, 1] }, (Queue.mk [] [2, 1]).toList.head?)
:::
O objetivo que sobra já aponta a diferença: um lado pega o *primeiro* de `back`, o outro pega o *último*.

## O que foi provado, e o que não foi
A *resposta* está certa em todos os casos. O *tempo* não foi provado: que a fila é rápida é argumento de papel, ou medição. Uma prova vale para o que está escrito nela, e só.
