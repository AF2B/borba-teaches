# Vetor cresce no fim, lista cresce na frente
topic: Vetores e listas
> Duas formas de guardar valores em ordem. O vetor é a escolha do dia a dia. A lista aparece mais como a escrita do próprio código.

<<<
:::scene 200 `(conj [1250 300] 990)`
caption: No vetor, o lugar barato é o fim.
tag a 90 100 1250 :dark
tag b 200 100 300 :dark
tag -c 300 100 990 :blue
text t 240 165 [1250 300]
step
step
  show c
  . t = [1250 300 990]
step
:::
---
:::scene 200 `(conj '(1250 300) 990)`
caption: Na lista, o lugar barato é a frente.
tag a 210 100 1250 :dark
tag b 330 100 300 :dark
arrow x 246,100 300,100
tag -c 90 100 990 :blue
arrow -y 120,100 172,100
text t 240 165 (1250 300)
step
step
  show c y
  . t = (990 1250 300)
step
:::
>>>
`conj` põe o item *onde for barato* para aquela coleção. Mesma função, lugares diferentes.
:::run
(conj [1250 300] 990)
(conj '(1250 300) 990)
:::

## O que você faz com um vetor
<<<
:::code prices;add-price
:::
---
:::run
(add-price 500)
prices
(count prices)
(nth prices 0)
:::
>>>
`add-price` devolveu um vetor novo. O `prices` continua com três itens, e vai continuar sempre.
:::ways
Pegar pela posição | Começa do zero. Fora do vetor, `get` dá `nil`. | second-price | (second-price [1250])
Pegar com garantia | `nth` falha quando não existe. Bom quando a falta é defeito. | - | (nth prices 1)
O vetor é função | Recebe a posição e devolve o item. | - | (prices 2)
Trocar um item | Outro vetor, com uma posição diferente. | - | (assoc prices 0 1000)
Aplicar uma função a um item | `update` lê, aplica e devolve o novo vetor. | - | (update prices 0 * 2)
Um pedaço | `subvec` não copia: aponta para o mesmo lugar. | without-first | (without-first prices)
Último | `peek` é imediato. `last` anda a coleção toda. | - | (peek prices)
Juntar dois | `into` leva os itens de um para o outro. | - | (into [1 2] [3 4])
:::
:::run
(get prices 99)
!(nth prices 99)
:::

## Por baixo dos panos: uma árvore bem baixa
Se cada mudança copiasse o vetor inteiro, seria lento. Ele é guardado como uma árvore com 32 lugares em cada nó.
:::scene 290 Chegar a qualquer item em poucos passos
tag root 240 45 raiz :dark
tag a 110 130 0..31 :dark
tag b 240 130 32..63 :dark
tag c 370 130 64..95 :dark
arrow x 205,62 125,110
arrow y 240,64 240,110
arrow z 275,62 355,110
text t 240 205 32 itens por bloco
text u 240 250 1 passo por nível
step Os itens ficam em blocos de 32 | Cada bloco é contíguo na memória, e isso o processador lê rápido.
step Procurar o item 70 | A raiz diz qual bloco tem o 70, e o bloco diz a posição. Dois passos.
  root :blue
  . c :blue
step Um milhão de itens | Quatro níveis de 32 já alcançam 1.048.576 itens. Na prática, o custo quase não muda.
  t = 32 x 32 x 32 x 32
  u = 4 níveis bastam
step Acrescentar copia pouco | Só o caminho até o bloco mudado é refeito. O resto é dividido com o vetor antigo. O episódio 09 mostra isso.
  b :ghost
  a :ghost
:::

## E a lista?
Ela é uma corrente: cada item aponta para o próximo. É rápida na frente e lenta no meio.
:::read
'(1 2 3) | O apóstrofo diz “não execute, é só dado”.
(list 1 2 3) | A mesma lista, sem apóstrofo.
(1 2 3) | Erro: tenta chamar o 1 como função.
:::
:::run
'(+ 1 2)
(+ 1 2)
(first '(+ 1 2))
!(1 2 3)
:::
Repare: `(+ 1 2)` é uma lista com três itens. Seu código é feito das mesmas listas que você usa para dados, e disso nascem as macros do episódio 27.

## Qual usar
:::read
Vetor | Quase sempre: dados em ordem, acesso por posição, acréscimo no fim.
Lista | Pilha, e código como dado.
Conjunto | Quando a pergunta é “está aqui?”. Episódio 08.
:::
