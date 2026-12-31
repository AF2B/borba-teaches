# Tupla junta o diferente, lista repete o igual
topic: Tuplas e listas
> Duas formas de agrupar valores. A tupla tem tamanho fixo e aceita tipos misturados. A lista tem qualquer tamanho e um tipo só.

<<<
:::scene 170 Tupla: um lugar para cada coisa
caption: `(String, Int)` tem sempre duas partes, nessa ordem.
frame pair 60 50 360 90 (String, Int)
tag a 165 95 "coffee"
tag b 330 95 1250 :blue
step
  a :white
step
  b :white
  a :blue
step
  a :white
  b :blue
:::
---
:::scene 170 Lista: quantos forem, todos iguais
caption: `[Int]` pode ter zero, três ou um milhão de números.
frame list 20 50 440 90 [Int]
tag -d 75 95 500 :blue
tag a 170 95 1250
tag b 270 95 300
tag c 365 95 990
step
step
  show d
step
:::
>>>
:::read
("coffee", 1250) | Um par. Parênteses e vírgula. Existe também com três partes ou mais.
fst item, snd item | A primeira e a segunda parte de um par.
[1250, 300, 990] | Uma lista. Colchetes e vírgula.
500 : prices | Uma lista nova, com 500 na frente. O `:` se lê *cons*.
[1, 2] ++ [3] | Duas listas emendadas.
[] | A lista vazia.
:::

## Por baixo dos panos: uma corrente de células
Os colchetes são um atalho. `[1250, 300, 990]` é `1250 : 300 : 990 : []`. Cada célula guarda um valor e o endereço da próxima.
:::scene 220 Pôr na frente é barato
tag -old 170 40 prices :dark
tag -new 60 40 more :dark
tag -d 60 120 500 :blue
tag a 170 120 1250
tag b 280 120 300
tag c 380 120 990
tag e 450 120 [] :ghost
arrow x 206,120 248,120
arrow y 310,120 350,120
arrow z 410,120 426,120
arrow -w 90,120 130,120
arrow -p 170,60 170,98
arrow -q 60,60 60,98
step Três células ligadas | Cada uma aponta para a próxima. A última aponta para `[]`, o fim.
  show old p
step `500 : prices` cria uma célula só | A nova célula aponta para a lista que já existia. Nada é copiado.
  show d w
  . show new q
step As duas listas convivem | `more` tem quatro itens e `prices` continua com três. Dividir as células é seguro, porque ninguém muda nada.
:::
Isso explica o custo de cada operação:
:::ways
Pôr na frente (`:`) | Uma célula nova. Custo fixo, qualquer que seja o tamanho. | withDelivery | withDelivery prices
Emendar (`++`) | Copia a lista da esquerda inteira. | - | prices ++ [100]
Contar (`length`) | Anda pela corrente do começo ao fim. | - | length prices
Pegar pela posição | Também anda. Lista não é feita para acesso por índice. | - | take 1 (drop 2 prices)
:::

## Funções prontas que você vai usar sempre
:::run
sum prices
maximum prices
reverse prices
take 2 prices
drop 2 prices
elem 300 prices
zip ["coffee", "bread"] prices
null []
:::

## O que não compila
Lista com tipos misturados não existe. Tuplas de tamanhos diferentes são tipos diferentes.
:::run
!['a', True]
!fst (1, 2, 3)
:::
`head` existe, mas derruba o programa quando a lista está vazia. O episódio 07 mostra o jeito seguro.
