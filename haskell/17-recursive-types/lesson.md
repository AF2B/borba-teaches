# Um tipo que contém a si mesmo
topic: Tipos recursivos
> Uma expressão pode ter expressões dentro. Uma árvore é feita de árvores menores. O tipo diz isso em uma linha, e a função que o percorre tem a mesma forma.

:::scene 300 `evaluate` em `2 * (3 + 4)`
tag root 240 40 Multiply :dark
tag two 120 130 2 :dark
tag plus 340 130 Add :dark
tag three 260 220 3 :dark
tag four 420 220 4 :dark
arrow a 215,60 140,110
arrow b 265,60 325,110
arrow c 325,150 275,200
arrow d 355,150 405,200
text note 130 270 de baixo para cima
step A conta é uma árvore | A multiplicação está no topo, porque é a última a acontecer.
step As folhas já são números | `Number 3` vale 3. É o caso base.
  three :blue
  four :blue
  two :blue
step Cada nó junta os dois lados | `Add` pede a resposta da esquerda e a da direita, e soma: 7.
  plus = 7 :blue
step O topo responde | 2 vezes 7 dá 14.
  root = 14 :blue
:::
<<<
:::code Expression;sample
:::
---
:::code evaluate
:::
>>>
:::run
evaluate sample
render sample
:::
Uma linha para cada caso do tipo. Onde o tipo repete `Expression`, a função chama a si mesma. Quando a forma do código segue a forma do dado, é difícil esquecer algo.

## A lista também é assim
A lista da linguagem é um tipo recursivo com símbolos no lugar dos nomes. Você poderia defini-la:
:::run
data List a = End | Cell a (List a) deriving Show
Cell 1 (Cell 2 End)
:::

## Uma árvore de busca
Menores à esquerda, maiores à direita. Para achar um valor, cada passo descarta um lado inteiro.
:::scene 290 `insert 4`
tag five 240 40 5
tag two 130 130 2
tag eight 350 130 8
arrow a 220,60 145,110
arrow b 260,60 335,110
tag new 420 40 4 :blue
tag -four 200 220 4 :blue
arrow -c 142,150 188,200
text note 330 250 comparações: 0
step Chega o 4 | A árvore tem 5, 2 e 8.
step 4 é menor que 5 | Desce para a esquerda. O lado do 8 nem é olhado.
  new @ 330 40
  . five :green
  . note = comparações: 1
step 4 é maior que 2 | Desce para a direita, que está vazia.
  two :green
  note = comparações: 2
step Vira uma folha nova | Só o caminho visitado (5 e 2) é recriado. O 8 é compartilhado com a árvore antiga.
  hide new
  show four c
:::
<<<
:::code Tree;insert
:::
---
:::code toList
:::
:::run
toList (foldr insert Empty [5, 2, 8, 1, 9])
insert 4 (insert 2 Empty)
:::
>>>
Com a árvore equilibrada, um milhão de itens pedem cerca de 20 comparações. Inserindo valores já em ordem, ela vira uma linha e perde a vantagem. O `Map`, do episódio 29, se equilibra sozinho.
