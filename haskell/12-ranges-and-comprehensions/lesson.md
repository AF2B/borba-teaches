# Descreva a lista que você quer
topic: Intervalos e compreensões
> A compreensão de listas parece a notação de conjuntos da matemática: “o quadrado de n, para cada n de 1 a 6, se n for par”.

:::scene 260 `[n * n | n <- [1 .. 6], even n]`
text g 80 40 n <- [1 .. 6]
text c 80 130 even n
text r 80 220 n * n
tag a 200 40 1
tag b 250 40 2
tag d 300 40 3
tag e 350 40 4
tag f 400 40 5
tag g6 450 40 6
tag -b2 250 130 2 :green
tag -e2 350 130 4 :green
tag -g2 450 130 6 :green
tag -x 250 220 4 :blue
tag -y 350 220 16 :blue
tag -z 450 220 36 :blue
step O gerador produz valores | `n <- [1 .. 6]` tira um número por vez da lista.
step O filtro escolhe | Só passa quem responde `True` para `even n`.
  show b2
  . show e2 g2
step A expressão monta o resultado | Para cada um que passou, calcula `n * n`.
  show x
  . show y z
:::
<<<
:::code evenSquares
:::
---
:::run
evenSquares 6
:::
>>>

## Leia da direita para a esquerda
:::read
[ ... , ... ] | Antes da barra, o que vai para a lista. Depois, de onde vem.
n <- lista | Um gerador. Leia “n saindo de lista”.
even n | Um filtro. Qualquer expressão que dê `Bool`.
(name, True) <- orders | Um gerador com padrão. Quem não combina é pulado, sem erro.
:::
:::ways
Dois geradores | O segundo roda inteiro para cada valor do primeiro. | menu | menu ["small", "large"] ["tea", "coffee"]
Padrão no gerador | Filtra e separa ao mesmo tempo. | paidNames | paidNames [("ana", True), ("bia", False)]
:::

## Intervalos
:::run
[1 .. 5]
[0, 5 .. 20]
[10, 8 .. 1]
['a' .. 'e']
take 3 [100 ..]
:::
Escrever os dois primeiros valores define o passo. Sem o fim, a lista é infinita, e isso não é problema: o próximo episódio explica.
Evite intervalo com `Double`. O passo é aproximado e o fim surpreende:
:::run
[0.1, 0.3 .. 1.0] :: [Double]
:::
O último valor passou de 1.0.

## Ferramentas de lista que valem decorar
`sort`, `sortOn` e `group` vivem no módulo `Data.List`.
:::ways
Ordenar por um critério | `Down` inverte a ordem. | ranking | ranking [("tea", 3), ("coffee", 9)]
Agrupar iguais | `group` junta vizinhos iguais, por isso o `sort` vem antes. | frequency | frequency "banana"
Pegar enquanto vale | Para no primeiro que falha. | - | takeWhile (< 10) [2, 4 ..]
Separar em dois grupos | Volta um par: quem passa e quem não passa. | - | span (/= ' ') "black coffee"
:::

## Compreensão ou `map` e `filter`?
As duas formas dizem o mesmo. Um passo só: `map` ou `filter`. Dois geradores, ou filtro e troca juntos: a compreensão lê melhor.
:::run
map (^ 2) (filter even [1 .. 6]) == evenSquares 6
:::
