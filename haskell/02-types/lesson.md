# O tipo diz quais peças encaixam
topic: Tipos
> Todo valor em Haskell tem um tipo, conhecido antes de o programa rodar. Peça que não encaixa é recusada na compilação, não no meio da execução.

:::scene 250 O compilador confere o encaixe
pipe in 0,110 185,110
pipe out 295,110 480,110
cube machine 240 108 isLarge | Int -> Bool
tag -number 0 0 250
tag -answer 0 0 True :blue
tag -word 60 50 "oi" :red
text -no 90 160 não é Int :red
step Entra o tipo certo | `isLarge` pede um `Int`. O 250 é um `Int`, então encaixa.
  number >> in
step Sai o tipo prometido | A resposta é sempre um `Bool`: `True` ou `False`.
  answer >> out
step O tipo errado não passa | `isLarge "oi"` nem vira programa. O erro aparece enquanto você escreve.
  show word
  . show no
:::

:::run
isLarge 250
!isLarge "oi"
:::
A mensagem diz as duas coisas que importam: o que a função esperava e o que recebeu.

## Os seis tipos do dia a dia
:::ways
`Int` | Inteiro de tamanho fixo. Rápido, serve para contar e indexar. | quantity
`Integer` | Inteiro sem limite. Cresce enquanto houver memória. | stars | stars
`Double` | Número com vírgula, aproximado. Bom para medida, ruim para dinheiro. | weight
`Bool` | Verdadeiro ou falso. Não existe “0 é falso”. | isPaid
`Char` | Um caractere, com aspas simples. | grade
`String` | Um texto, com aspas duplas. | city
:::

## Você não precisa escrever todos
O compilador deduz o tipo olhando o uso. `:type` mostra o que ele deduziu.
<<<
:::run
:type isLarge
:type isPaid
:type 'A'
:type not
:::
---
Mesmo assim, escreva a assinatura das funções do topo do arquivo. Ela documenta a intenção e faz o erro aparecer no lugar certo.
Leia `Int -> Bool` como “recebe um `Int`, devolve um `Bool`”. Nome de tipo começa com maiúscula. Nome de valor começa com minúscula.
>>>

## Por baixo dos panos: o tipo some
:::scene 260 Do texto ao programa
frame source 15 60 150 90 você escreve
text a 90 90 n :: Int
text b 90 120 n > 100
cube ghc 240 108 GHC | confere
frame binary 325 60 140 90 o que roda
text -c 395 105 n > 100
arrow one 168,108 182,108
arrow two 298,108 322,108
step O tipo existe para o compilador | Ele lê os tipos, confere cada encaixe e usa essa informação para gerar código bom.
step Depois ele é apagado | O programa pronto não carrega a etiqueta `Int` ao lado do número. Conferir tipo não custa nada enquanto o programa roda.
  show c
:::

## O limite do `Int`
`Int` tem 64 bits nesta máquina. Quando estoura, ele dá a volta *em silêncio*. `Integer` não estoura.
:::run
maxBound :: Int
maxBound + 1 :: Int
9223372036854775807 + 1 :: Integer
:::
Por isso, dinheiro e contagem sem teto conhecido usam `Integer`.
