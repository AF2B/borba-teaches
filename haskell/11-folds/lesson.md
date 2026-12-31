# Dobrar uma lista até sobrar um valor
topic: Dobras (fold)
> Somar, achar o maior, contar, juntar textos: é sempre a mesma caminhada, só muda a conta. `fold` é essa caminhada pronta.

:::scene 260 `foldl' (+) 0 [5, 3, 2]`
tag start 70 60 0 :blue
tag a 170 60 5
tag b 270 60 3
tag c 370 60 2
cube op 240 185 +
text name 390 200 parcial: 0
step Um valor inicial e a lista | O 0 é a resposta para a lista vazia.
step 0 + 5 | O acumulador encontra o primeiro item.
  start @ 170 60
  hide a
  . op = 0 + 5
  . start = 5
  . name = parcial: 5
step 5 + 3 | A resposta parcial anda para o próximo.
  start @ 270 60
  hide b
  op = 5 + 3
  . start = 8
  . name = parcial: 8
step 8 + 2 | A lista acabou. O acumulador é o resultado.
  start @ 370 60
  hide c
  op = 8 + 2
  . start = 10
  . name = parcial: 10
:::
:::read
foldl' passo inicial lista | Anda da esquerda para a direita, com o acumulador já calculado a cada passo.
passo :: b -> a -> b | Recebe o acumulador e o item, devolve o novo acumulador.
foldr passo inicial lista | Troca cada `:` por `passo` e o `[]` por `inicial`.
passo :: a -> b -> b | Aqui a ordem é outra: primeiro o item, depois o resultado do resto.
:::

## `foldr` troca as peças da lista
:::scene 250 `foldr (+) 0`
tag a 60 60 5
text p1 110 60 :
tag b 160 60 3
text p2 210 60 :
tag c 260 60 2
text p3 310 60 :
tag e 360 60 [] :ghost
text r 240 170 5 : (3 : (2 : []))
step A lista de verdade | Valores ligados por `:` e terminados em `[]`.
step Troque cada `:` por `+` | A estrutura fica igual, só mudam os sinais.
  p1 = +
  p2 = +
  . p3 = +
step Troque o `[]` por 0 | Virou uma conta comum: `5 + (3 + (2 + 0))`.
  e = 0 :blue
  . r = 5 + (3 + (2 + 0))
:::
Por isso `foldr (:) []` devolve a mesma lista. E por isso ele serve para construir listas novas.

## Qual usar
:::ways
`foldl'` | O resultado é um número ou outro valor pequeno. Não acumula contas. | total | total prices
`foldr` para construir | O resultado é uma lista ou outra estrutura. | doubled | doubled prices
`foldr` para parar cedo | Se a resposta já está decidida, o resto não é visitado. | hasFree | hasFree [5, 0, 1 `div` 0]
Com função pronta | `max`, `min`, `+`, `*` já servem de passo. | highest | highest 0 prices
:::
Existe também `foldl`, sem apóstrofo. Ele acumula promessas, como o acumulador sem `!`. Prefira `foldl'`.

## Você já usava sem saber
Estas são dobras prontas. Use a pronta sempre que existir: o nome conta a intenção.
:::run
sum prices
product prices
and [True, False]
any (> 4) prices
all (> 4) prices
concat [[1, 2], [3]]
concatMap show prices
:::
