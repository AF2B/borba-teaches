# Só o que alguém pediu é calculado
topic: Preguiça
> Uma lista infinita cabe na memória, porque só existe o pedaço que alguém olhou. Isso separa duas decisões: como produzir e quanto usar.

:::scene 230 `take 3 powers`
tag a 60 90 ? :ghost
tag b 160 90 ? :ghost
tag c 260 90 ? :ghost
tag d 360 90 ... :ghost
arrow x 80,90 138,90
arrow y 180,90 238,90
arrow z 280,90 328,90
text who 240 180 ninguém pediu ainda
step A lista infinita é uma promessa | `powers` diz como produzir o próximo valor. Nada foi produzido.
step `take 3` pede o primeiro | Uma célula é calculada. A próxima continua como promessa.
  who = take pediu 1
  . a = 1 :blue
step Pede mais dois | Cada valor nasce do anterior, na hora.
  who = take pediu 3
  b = 2 :blue
  . c = 4 :blue
step E para | O resto nunca é calculado. Nenhum laço infinito aconteceu.
  who = o resto não existe
:::
<<<
:::code powers;firstAbove
:::
---
:::run
take 8 powers
firstAbove 1000
:::
>>>

## Até onde vai o cálculo
Pedir um valor não calcula tudo o que está dentro. O Haskell para na primeira peça visível: a primeira célula da lista, o lado de fora do par, o número pronto. O nome é *weak head normal form*, ou WHNF.
:::scene 220 `let pair = id (1 + 1, 2 + 2)`
frame box 90 60 300 100 pair
tag a 165 110 1 + 1 :ghost
tag b 310 110 2 + 2 :ghost
text t 240 195 promessa inteira
step Ninguém olhou | Nem o par existe ainda. É uma conta por fazer.
step Alguém olha o par | O par aparece, com duas promessas dentro.
  box :white
  t = seq pair ()
step Alguém pede a primeira parte | Só ela é calculada. A segunda continua esperando.
  a = 2 :blue
  t = fst pair
:::
:::run
let pair = id (1 + 1, 2 + 2) :: (Int, Int)
:sprint pair
pair `seq` ()
:sprint pair
fst pair
:sprint pair
:::
`id` devolve o que recebe. Está ali só para o par também ser uma conta por fazer: escrito direto, o GHC já montaria o par, com as duas promessas dentro.
`seq a b` calcula `a` até a primeira peça e depois devolve `b`. O `!` do episódio 09 usa a mesma ideia.

## O que a preguiça dá
:::ways
Separar produção de uso | Produza tudo o que existe, corte onde quiser. | - | takeWhile (< 100) powers
Definir uma lista por ela mesma | `primes` usa os primos já achados para testar os próximos. | primes | take 10 primes
Não pagar pelo que não usa | O primeiro que serve encerra a busca. | - | any even [1 ..]
:::

## O que a preguiça cobra
:::read
Memória | Promessas acumuladas ocupam espaço. É o caso do acumulador sem `!`.
Listas longas guardadas | Se um nome segura o começo de uma lista enorme, ela fica inteira na memória.
Hora do erro | A falha aparece quando alguém usa o valor, talvez longe de onde ele nasceu.
:::
:::run
let broken = [1, 1 `div` 0, 3] :: [Int]
length broken
!sum broken
:::
`length` não olhou os valores, então não viu problema. `sum` olhou.
Regra prática: preguiça para estruturas e fluxo, cálculo imediato para acumuladores e para campos de número.
