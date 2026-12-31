# Uma habilidade que vários tipos têm
topic: Classes de tipos
> `==` compara números, textos e datas, cada um do seu jeito. Uma classe é o contrato: “todo tipo daqui sabe fazer isto”. A instância é como cada tipo cumpre.

:::scene 280 `display` escolhe pelo tipo
cube call 100 130 display
tag cents 340 40 Cents 1250 :dark
tag size 340 130 Large :dark
tag pair 345 220 (Large, Cents 1250) :dark
arrow a 158,110 268,45
arrow b 160,130 302,130
arrow c 158,150 218,206
text out 100 245 ?
step Um nome, várias versões | `display` existe para cada tipo que tem uma instância.
step Com `Cents` | Usa a instância de `Cents`.
  cents :blue
  . out = "12.50"
step Com `Size` | Outra instância, outro código. Quem escolhe é o tipo, durante a compilação.
  cents :dark
  size :blue
  . out = "L"
step Com um par | A instância do par usa as duas anteriores. Elas se combinam sozinhas.
  size :dark
  pair :blue
  . out = "L 12.50"
:::
<<<
:::code Display;instance Display Size
:::
---
:::run
display (Cents 1250)
display Large
display (Large, Cents 1250)
!display True
:::
>>>
Não é a classe das linguagens orientadas a objeto. Aqui ela não guarda dados nem cria objetos: é uma lista de funções que o tipo promete ter.

## Pedir só o necessário
<<<
:::code biggest
:::
---
:::run
biggest 0 [3, 9, 4]
biggest 'a' "coffee"
:type biggest
!biggest not [not]
:::
>>>
Leia `Ord a => a -> [a] -> a` como “para qualquer tipo que tenha ordem”. Funções não têm ordem, então a última linha é recusada.

## As classes que você encontra todo dia
:::read
Eq | `==` e `/=`.
Ord | `<`, `max`, `compare`. Exige `Eq`.
Show | Virar texto para quem programa. Para clientes, faça a sua, como `Display`.
Enum, Bounded | Sequência, primeiro e último.
Num, Integral, Fractional | Contas. `Integral` tem `div`, `Fractional` tem `/`.
Semigroup, Monoid | Juntar valores. Episódio 23.
Functor, Applicative, Monad | Trabalhar dentro de uma caixa. Episódios 24, 25 e 27.
:::
Nas quatro primeiras linhas, `deriving` escreve a instância. Prefira isso a escrever à mão.

## Toda classe tem leis
Uma instância deve respeitar o que se espera do nome. Em `Eq`, todo valor é igual a si mesmo. Em `Ord`, se `a <= b` e `b <= c`, então `a <= c`. O compilador *não* confere: é responsabilidade sua, e se verifica com testes.
Um tipo tem no máximo uma instância de cada classe. Precisa de outro comportamento? Crie um `newtype`, como o `Down` do episódio 12.

## Por baixo dos panos: um argumento escondido
:::scene 220 O que o `=>` vira
frame hidden 20 60 180 100 Ord Int
text f1 110 90 compare
text f2 110 130 max
cube fn 340 108 biggest
arrow a 204,110 280,110
text extra 240 205 argumento a mais
step Uma tabela de funções | Cada instância vira um registro com as funções da classe. O nome técnico é *dicionário*.
step O compilador passa a tabela | `biggest` recebe um argumento que você não vê: o dicionário do tipo.
  hidden :blue
  fn :blue
step Lá dentro, `max` vem da tabela | Com `-O`, o GHC costuma trocar a busca pela função certa, e o custo some.
  f2 :green
:::
