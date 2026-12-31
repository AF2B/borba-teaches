# A função que recebe a regra
topic: Funções de ordem superior
> Uma função pode receber outra e pode devolver outra. É assim que um laço vira uma palavra: `map`, `filter`, `foldl`. Nas provas, essas palavras já têm teoremas prontos.

:::scene 260 `twice (· * 3) 2`
cube one 150 130 · * 3
cube two 330 130 · * 3
tag a 45 130 2
tag -b 240 130 6 :blue
tag -c 440 130 18 :blue
arrow x 69,130 92,130
arrow y 208,130 218,130
arrow z 388,130 412,130
step A regra chega como argumento | `twice` não sabe o que a função faz. Só sabe usá-la duas vezes.
step Primeira vez | 2 vezes 3 dá 6.
  one :blue
  . show b
step Segunda vez | O resultado volta para a mesma função. 6 vezes 3 dá 18.
  one :white
  two :blue
  . show c
:::
<<<
:::code twice;discount
:::
---
:::run
#eval twice (· * 3) 2
#eval discount 10 1250
#check discount 10
#check twice
:::
Os parênteses de `(f : Nat → Nat)` dizem que o argumento é uma função.
>>>

## `map` por dentro
<<<
:::code mapList
:::
---
:::run
#eval mapList (· + 1) [3, 7]
#eval [3, 7].map (· + 1)
#eval ["ana", "bia"].map String.length
:::
A versão da biblioteca faz o mesmo e aceita qualquer tipo. Como isso funciona fica para o episódio 13.
>>>

## Dobrar: de muitos para um
:::scene 230 `[5, 3, 2].foldl (· + ·) 0`
tag a 120 35 5 :dark
tag b 240 35 3 :dark
tag c 360 35 2 :dark
cube acc 240 128 0 | acumulador
step Começa com o zero | O segundo argumento é o ponto de partida.
step Cada item entra na conta | 0 + 5, depois 5 + 3.
  a :blue
  acc = 5
  . b :blue
  . acc = 8
step Sobra um valor | 8 + 2. A lista acabou, e o acumulador é a resposta.
  c :blue
  . acc = 10
:::
O lado por onde começa muda o agrupamento. Mostrando a conta em texto:
:::run
#eval [1, 2, 3].foldl (fun acc x => s!"({acc}+{x})") "0"
#eval [1, 2, 3].foldr (fun x acc => s!"({x}+{acc})") "0"
#eval [1, 2, 3].foldl (· - ·) 10
:::

## Ler de cima para baixo
<<<
:::code report
:::
---
:::run
#eval report [1250, 300, 990]
:::
`x |>.f` é o mesmo que `(x).f`. Cada linha é um passo: escolher, mudar, somar.
>>>

## Formas de escrever a regra
:::ways
Ponto | Quando o argumento aparece uma vez. | - | #eval [1, 2].map (· + 10)
`fun` | Quando ele precisa de nome. | - | #eval [1, 2].map fun n => n * n
Uma função pelo nome | Não repita o argumento à toa. | - | #eval [1, 0].map Nat.succ
Uma função incompleta | `discount 10` ainda espera o preço. | - | #eval [1000, 200].map (discount 10)
Composta | Da direita para a esquerda. | - | #eval [1, 2].map (Nat.succ ∘ Nat.succ)
:::
A função sem nome também aceita casos:
:::run
#eval [0, 1, 5].map fun
  | 0 => "none"
  | n + 1 => s!"one and {n} more"
:::

## Por baixo dos panos
:::scene 220 `discount 10` é um objeto
frame box 130 50 220 120 função guardada
tag code 240 95 código :dark
tag p 240 140 percent = 10 :blue
text note 240 195 espera: price
step O código é um só | Todas as funções feitas por `discount` usam as mesmas instruções.
step O valor vai junto | O 10 fica guardado ao lado. Esse par se chama *closure*.
  p :green
step Quando o preço chega, roda | Só então há conta. Antes disso, é um valor como outro.
  note = 1250 dá 1125
:::
