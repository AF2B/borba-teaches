# Nada muda, e mesmo assim é rápido
topic: Estruturas persistentes
> Toda coleção do Clojure é imutável. Parece caro: uma cópia a cada mudança? Não, porque a versão nova reaproveita quase tudo da antiga.

:::scene 300 `(assoc v 5 :novo)`
tag r1 150 40 raiz :dark
tag a 60 120 0-3 :dark
tag b 150 120 4-7 :dark
tag c 240 120 8-11 :dark
arrow x 128,58 78,102
arrow y 150,58 150,102
arrow z 172,58 222,102
tag -r2 390 40 raiz 2 :blue
tag -b2 390 120 4-7 :blue
arrow -p 390,58 390,102
arrow -q 360,58 254,100
text t 240 200 v tem 12 itens
text u 240 250 ninguém copiou 12 itens
step Um vetor guardado como árvore | Aqui os blocos têm 4 itens para caber no desenho. De verdade, são 32.
step Trocar o item 5 | Só o bloco que tem o item 5 é copiado, com a mudança.
  t = copia o bloco 4-7
  show b2
step Uma raiz nova | Ela aponta para o bloco novo e para os blocos antigos que não mudaram.
  t = e uma raiz
  show r2 p q
step As duas versões convivem | Quem tem a raiz antiga vê o vetor antigo. Quem tem a nova vê o novo.
  t = v continua igual
  r1 :green
  . r2 :green
:::
O nome é *compartilhamento estrutural*. Só é seguro porque ninguém altera os blocos divididos.
<<<
:::code before;after
:::
:::run
before
after
:::
---
:::code first-order;second-order
:::
:::run
second-order
(identical? (:address first-order) (:address second-order))
:::
>>>
`identical?` confirmou: os dois pedidos apontam para o mesmo endereço, o mesmo objeto na memória.

## O número, medido
Um vetor com um milhão de itens, Clojure 1.12.6, Java 25, i5-12400F:
:::read
Trocar mil itens, um por vez | 0,1 ms no total. Copiar o vetor mil vezes seria inviável.
Montar com `conj` | 20 ms.
Montar com transiente | 16 ms.
Montar com `into` | 10 ms. Já usa transiente por dentro, e é a forma mais simples.
:::

## O que você ganha
:::scene 220 Passar um valor sem medo
tag v 60 110 order :dark
tag f 230 60 outra função :dark
tag g 230 160 outra thread :dark
text -one 405 60 não altera
text -two 405 160 não altera
arrow x 103,100 140,74
arrow y 103,120 140,146
step Você entrega o pedido a outra função | Em muitas linguagens, ela poderia mudar o seu objeto sem avisar.
step Aqui não pode | O máximo que ela faz é devolver outro valor. O seu continua como estava.
  f :blue
  . show one
step Vale também para threads | Dois pedaços do programa leem o mesmo dado ao mesmo tempo, sem trava.
  g :blue
  . show two
:::
Também dá para guardar versões antigas de graça: desfazer uma ação é voltar a usar o valor anterior.

## Igualdade olha o conteúdo
:::run
(= {:a 1, :b 2} {:b 2, :a 1})
(= [1 2 3] (conj [1 2] 3))
(= #{1 2} #{2 1})
(= {:a [1 {:b 2}]} {:a [1 {:b 2}]})
:::
Compare estruturas inteiras com um `=`. E como o valor não muda, ele serve de chave de mapa, mesmo quando é um vetor ou outro mapa:
:::run
({[0 0] :start, [3 4] :goal} [3 4])
:::

## Transiente: mudar só aqui dentro
Quando um laço monta uma coleção grande, dá para usar uma versão que muda, *sem que ninguém de fora veja*.
<<<
:::code squares
:::
---
:::read
transient | Abre uma versão que pode mudar, só para esta função.
conj! assoc! | Como `conj` e `assoc`, com exclamação. Use sempre o valor devolvido.
persistent! | Fecha. O resultado é um vetor comum, e o transiente não serve mais.
:::
:::run
(squares 5)
:::
>>>
A função continua pura vista de fora. Comece pela forma simples e só use transiente quando a medida mostrar que vale.
