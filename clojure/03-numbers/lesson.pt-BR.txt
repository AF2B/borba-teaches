# A divisão não perde nada
topic: Números e operadores
> Dividir 7 por 2 dá `7/2`, uma fração exata. E se um inteiro passa do limite, o programa avisa em vez de dar um número errado.

:::scene 250 Dividir 20 itens em caixas de 6
tag all 70 110 20 :dark
cube split 240 108 20 por 6
tag -q 410 60 3 :blue
tag -r 410 160 2 :blue
arrow in 94,110 180,110
arrow -a 300,85 386,65
arrow -b 300,135 386,155
step Entram 20 itens | Cada caixa leva 6. A conta é só com inteiros.
step `quot` diz quantas caixas encheram | 3 caixas. A parte quebrada é descartada.
  show q a
step `rem` diz quanto sobrou | Sobram 2. Juntando: 3 vezes 6, mais 2, volta a 20.
  show r b
:::
<<<
:::code full-boxes;leftover
:::
---
:::run
(full-boxes 20)
(leftover 20)
(/ 20 6)
(/ 20 5)
:::
>>>
`/` com inteiros dá um inteiro quando a conta é exata e uma fração quando não é. Nada se perde no caminho.

## Não existe “quem calcula primeiro”
Na escola, a multiplicação vem antes da soma. Aqui os parênteses já dizem tudo, então não há regra para decorar.
:::scene 250 `(+ 2 (* 3 4))`
tag top 240 50 + :dark
tag two 130 130 2 :dark
tag mul 350 130 * :dark
tag three 290 210 3 :dark
tag four 410 210 4 :dark
arrow a 218,68 150,110
arrow b 262,68 330,110
arrow c 332,148 300,190
arrow d 368,148 400,190
step O desenho da conta está na escrita | Cada parêntese é um galho da árvore.
step Primeiro as folhas | `(* 3 4)` vale 12.
  hide three four c d
  . mul = 12 :blue
step Depois o topo | 2 mais 12 dá 14.
  hide two mul a b
  . top = 14 :green
:::
:::run
(+ 2 (* 3 4))
(* (+ 2 3) 4)
(+ 1 2 3 4)
(< 1 5 10)
:::
Repare nas duas últimas: a função aceita quantos valores você quiser. `(< 1 5 10)` pergunta se estão em ordem crescente.

## Passou do limite? Ele avisa
O inteiro normal é o `Long`, de 64 bits. Se a soma não cabe, a conta falha em vez de dar a volta em silêncio.
:::run
Long/MAX_VALUE
!(+ Long/MAX_VALUE 1)
(+' Long/MAX_VALUE 1)
(* 99999999999N 99999999999N)
:::
:::read
+' | Soma que passa para inteiro sem limite quando precisa.
42N | Um inteiro sem limite, `BigInt`.
12.50M | Um decimal exato, `BigDecimal`.
:::

## Três armadilhas
<<<
### `Double` é aproximado
`0.1` não cabe exato em binário.
:::run
(+ 0.1 0.2)
(+ 0.1M 0.2M)
:::
Dinheiro fica em centavos inteiros ou em `BigDecimal`, nunca em `Double`.
---
### Dividir por zero
Com inteiros, falha. Com `Double`, vira infinito.
:::run
!(/ 1 0)
(/ 1.0 0)
:::
>>>
### Calcular porcentagem com inteiros
Multiplique antes e divida depois. Ao contrário, `(quot percent 100)` daria sempre zero.
<<<
:::code discount
:::
---
:::run
(discount 999 10)
(* 999 (quot 10 100))
:::
>>>
O desconto foi arredondado para baixo: 99,9 virou 99. Para onde vai o centavo é uma regra do negócio, então escreva essa decisão na descrição da função.

## Outras contas úteis
:::ways
Resto com sinal do divisor | `mod` acompanha o divisor; `rem` acompanha o primeiro número. | - | [(mod -7 2) (rem -7 2)]
Mais um, menos um | `inc` e `dec` aparecem em todo lugar. | - | [(inc 5) (dec 5)]
Maior e menor | Com quantos valores quiser. | - | [(max 3 9 4) (min 3 9 4)]
Arredondar | `Math` é do Java. O meio vai para cima. | - | [(Math/round 2.4) (Math/round 2.5)]
Fração para decimal | `double` aproxima. | average | (average 7 2)
Texto para número | Devolve `nil` quando não é um número. | - | [(parse-long "42") (parse-long "x")]
:::

## Por baixo dos panos: o número numa caixa
:::scene 210 `Long` e `long`
frame box 60 60 150 90 Long
tag inner 135 105 42 :dark
tag raw 360 105 42 :blue
text a 135 180 objeto
text b 360 180 64 bits diretos
step Um número comum é um objeto | Para caber numa coleção, o 42 vai dentro de um objeto `Long`. Há um endereço a seguir até ele.
  box :white
step Dentro de uma conta, pode ser direto | Em `let` e `loop`, o compilador do Clojure usa o número puro quando sabe o tipo. A conta fica na velocidade do processador.
  box :ghost
  raw :green
:::
Você não escolhe isso no dia a dia. Importa em laço com milhões de contas, e aí se mede antes.
