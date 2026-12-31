# Número inteiro e número com vírgula não se misturam
topic: Números e operadores
> Haskell não converte um número em outro por conta própria. Você diz quando converter, e a conta fica sem surpresa.

:::scene 250 Dividir inteiros dá dois resultados
pipe in 0,108 185,108
pipe up 295,108 350,108 350,48 455,48
pipe down 295,132 350,132 350,178 455,178
cube split 240 108 6 por caixa
tag -items 0 0 20
tag -full 0 0 3 :blue
tag -rest 0 0 2 :blue
text -a 410 90 div
text -b 410 220 mod
step Entram 20 itens | Cada caixa leva 6. A conta é feita só com inteiros.
  items >> in
step `div` diz quantas caixas encheram | `20 div 6` dá 3. A parte quebrada é descartada.
  show a
  full > up
step `mod` diz quanto sobrou | `20 mod 6` dá 2. Juntando: 3 vezes 6, mais 2, volta a 20.
  show b
  rest > down
:::
<<<
:::code fullBoxes;leftover
:::
---
:::run
fullBoxes 20
leftover 20
20 `divMod` 6
:::
>>>
A crase transforma uma função em operador, no meio dos dois números. `div 20 6` é a mesma conta, com a função na frente.

## Para ter vírgula, converta
`/` só aceita número com fração. Dividir dois `Int` com `/` não compila. `fromIntegral` faz a passagem.
:::scene 230 A ponte entre os dois mundos
frame ints 15 60 130 130 Int
frame doubles 335 60 130 130 Double
tag a 80 95 7
tag b 80 150 2
tag -c 400 95 7.0 :blue
tag -d 400 150 2.0 :blue
arrow one 148,95 330,95
arrow two 148,150 330,150
text bridge 240 122 fromIntegral
step Dois inteiros | `total` e `count` são `Int`. O operador `/` não existe para eles.
step Cada um atravessa a ponte | `fromIntegral` cria o número equivalente do outro lado. O original continua como era.
  show c
  . show d
step Agora `/` funciona | `7.0 / 2.0` dá `3.5`.
:::
<<<
:::code average
:::
---
:::run
average 7 2
!length [1, 2, 3] / 2
:::
>>>

## Quem calcula primeiro
Chamar função vem antes de qualquer operador. Depois valem as regras da escola: potência, multiplicação e divisão, soma e subtração.
:::run
2 + 3 * 4
(2 + 3) * 4
negate 2 + 10
2 ^ 3 ^ 2
:info (+)
:::
`infixl 6` quer dizer: agrupa pela esquerda, com força 6. Quanto maior o número, mais cedo a conta acontece. `^` agrupa pela direita, por isso `2 ^ 3 ^ 2` é `2 ^ 9`.

## Três armadilhas
<<<
### Fração é aproximada
`Double` guarda o número em binário, com espaço limitado. `0.1` não cabe exato.
:::run
0.1 + 0.2 :: Double
:::
Dinheiro fica em centavos inteiros, nunca em `Double`.
---
### Divisão por zero para o programa
Com inteiros, é uma falha. Com `Double`, vira infinito.
:::run
!1 `div` (0 :: Int)
1 / 0 :: Double
:::
>>>
### O meio vai para o par
`round` arredonda o meio para o par mais próximo, e não sempre para cima:
:::run
map rounded [0.5, 1.5, 2.5]
:::
:::ways
`div` e `mod` | O resto acompanha o sinal do divisor. Use por padrão. | - | (-7) `divMod` 2
`quot` e `rem` | A divisão corta em direção ao zero. É a instrução direta do processador. | - | (-7) `quotRem` 2
`floor` e `ceiling` | De fração para inteiro, para baixo ou para cima. | - | (floor 2.7, ceiling 2.1)
Número negativo | Vai entre parênteses quando é argumento. | - | abs (-5)
:::
