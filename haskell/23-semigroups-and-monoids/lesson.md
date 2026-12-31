# Juntar dois e obter um do mesmo tipo
topic: Semigroup e Monoid
> Textos se emendam, listas se emendam, resumos se somam. Quando juntar não depende de como você agrupa, dá para dividir o trabalho em partes.

:::scene 270 Tanto faz como você agrupa
tag a 70 40 500
tag b 180 40 1250
tag c 290 40 300
tag d 400 40 80
tag -ab 125 130 1750 :blue
tag -cd 345 130 380 :blue
tag -all 235 220 2130 :green
arrow -e 80,60 110,110
arrow -f 170,60 140,110
arrow -g 300,60 330,110
arrow -h 390,60 360,110
arrow -i 150,150 205,200
arrow -j 325,150 265,200
step Quatro valores | Queremos o total. Podemos somar da esquerda para a direita.
step Ou em pares, ao mesmo tempo | Cada par pode ficar com um processador diferente.
  show e f ab
  . show g h cd
step O resultado é o mesmo | `(a <> b) <> (c <> d)` é igual a `((a <> b) <> c) <> d`. Isso é *associatividade*.
  show i j
  . show all
:::
:::read
one <> other | Junta dois valores do mesmo tipo. É a classe `Semigroup`.
mempty | O valor que não muda nada ao ser juntado. É a classe `Monoid`.
mconcat list | Junta todos.
foldMap f list | Transforma cada item com `f` e junta tudo.
:::
:::run
"strong " <> "coffee"
[1, 2] <> [3]
mconcat ["a", "b", "c"]
"abc" <> mempty
:::

## O seu próprio monoide
<<<
:::code Summary;instance Semigroup Summary;instance Monoid Summary
:::
---
:::code single;summarize
:::
:::run
summarize [500, 1250, 300]
summarize [500] <> summarize [1250, 300]
summarize []
:::
>>>
Resumir tudo de uma vez ou resumir partes e juntar dá o mesmo. É assim que se processa um arquivo enorme em pedaços, ou se soma o resumo de hoje ao de ontem.

## Números têm mais de um jeito de juntar
Soma ou multiplicação? O Haskell não escolhe por você. Um `newtype` diz qual.
:::run
import Data.Monoid
getSum (foldMap Sum [1, 2, 3, 4])
getProduct (foldMap Product [1, 2, 3, 4])
getAny (foldMap (Any . even) [1, 2, 3])
!1 <> 2 :: Int
:::

## As leis
:::read
(a <> b) <> c  ==  a <> (b <> c) | Associativa: o agrupamento não importa.
mempty <> a  ==  a | O vazio à esquerda não muda nada.
a <> mempty  ==  a | Nem à direita.
:::
A *ordem* pode importar: `"a" <> "b"` não é `"b" <> "a"`. O que não importa é onde ficam os parênteses.
Aqui `mempty` tem `largest = 0`, e isso só respeita a lei porque valor de pedido nunca é negativo. Com negativos, `mempty <> single (-5)` daria 0 no maior:
:::run
mempty <> single 5 == single 5
mempty <> single (-5) == single (-5)
:::
A lei falhou, e o teste mostrou. Toda instância merece um teste das leis com valores variados.

## Subtração não serve
:::run
(10 - 5) - 2
10 - (5 - 2)
:::
O agrupamento muda o resultado, então subtração não forma um `Semigroup`. A média também não: guarde soma e quantidade, junte, e divida no fim.
