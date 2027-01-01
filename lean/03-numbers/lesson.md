# Três menos cinco é zero
topic: Números
> Em Lean toda função responde sempre, então as contas “proibidas” ganham um valor combinado. Saber quais são evita surpresa em programa e em prova.

:::scene 250 A mesma conta em dois tipos
text a 110 40 Nat
text b 360 40 Int
tag x 110 95 3 - 5 :dark
tag y 360 95 3 - 5 :dark
tag -p 110 190 0 :red
tag -q 360 190 -2 :green
arrow -m 110,115 110,168
arrow -n 360,115 360,168
step Três menos cinco | Os números são iguais. Muda só o tipo.
step Em `Nat`, para no zero | Não existe natural negativo. A subtração é *truncada*.
  show m
  . show p
step Em `Int`, há sinal | O resultado é o que a escola ensinou.
  show n
  . show q
:::
:::run
#eval 3 - 5
#eval (3 : Int) - 5
#eval 10 / 0
#eval 10 % 0
#eval (1.0 : Float) / 0
:::
Dividir natural por zero dá 0. É uma escolha, não um erro de conta: a função precisa ter resposta para toda entrada. Quem usa é que deve provar, ou conferir, que o divisor não é zero.

## Quando isso importa, mostre no tipo
<<<
:::code subtract?;difference
:::
---
:::run
#eval subtract? 5 3
#eval subtract? 3 5
#eval difference 3 5
:::
O `?` no fim do nome é costume: a função devolve `Option`, um tipo que avisa que pode não haver resposta. Episódio 12.
>>>

## Divisão inteira
<<<
:::code pack
:::
---
:::run
#eval pack 20
#eval 3 * boxSize + 2
#eval (-7 : Int) / 2
#eval (-7 : Int) % 2
:::
>>>
Em `Int`, `%` nunca é negativo quando o divisor não é zero. Por isso `-7 / 2` dá -4, com resto 1.

## Números de tamanho fixo
`Nat` e `Int` crescem o quanto for preciso. Para falar com hardware, rede ou arquivos, há tipos que dão a volta:
:::run
#eval (255 : UInt8) + 1
#eval (0 : UInt8) - 1
#eval UInt64.size
#eval (2 : Nat) ^ 100
:::
:::ways
`Nat` | Contar, indexar, provar. A escolha padrão. | - | #eval (7 : Nat) + 3
`Int` | Quando o negativo faz sentido, como um saldo. | - | #eval (3 : Int) - 10
`UInt8` até `UInt64` | Bytes e palavras da máquina. Dão a volta. | - | #eval (250 : UInt8) + 10
`Fin n` | De 0 até n - 1. Também dá a volta. | - | #eval (4 : Fin 5) + 3
`Float` | Medidas. As igualdades da matemática não valem nele. | - | #eval (0.1 : Float) + 0.2 == 0.3
:::

## Por baixo dos panos: dois rostos do mesmo número
:::scene 270 O 3 para o núcleo e para a máquina
text a 240 25 para provar
tag z 95 75 zero :dark
tag s1 190 75 succ :dark
tag s2 285 75 succ :dark
tag s3 380 75 succ :dark
arrow x 224,75 252,75
arrow y 129,75 157,75
arrow w 319,75 347,75
text -b 240 150 para calcular
tag -m 240 205 0000 0011 :blue
step Nas provas, `Nat` é uma escada | Zero, ou o sucessor de outro natural. Três é `succ (succ (succ zero))`.
step No programa, é um número binário | Lean troca a escada por aritmética da máquina, e usa inteiros grandes quando passa de 63 bits.
  show b
  . show m
step Você usa os dois | A definição simples deixa provar. A troca deixa rápido. `2 ^ 100` sai na hora.
:::
