# Dividir o programa e escolher o que mostrar
topic: Módulos e cabal
> Um módulo é um arquivo com uma porta. O que está na lista de exportação sai; o resto fica escondido e pode mudar sem quebrar ninguém.

:::scene 280 `Shop.Price` por dentro e por fora
frame module 20 50 270 200 Shop.Price
tag type 215 90 Price :green
tag parse 215 150 parse :green
tag render 215 210 render :green
tag digits 85 110 digits :ghost
tag ctor 85 180 Price n :ghost
cube main 400 145 main
arrow a 258,90 338,125
arrow b 258,150 338,150
arrow c 265,210 338,175
text -no 400 40 não enxerga :red
step O que está na lista sai | O tipo `Price`, `parse` e `render`. Quem importa só vê isso.
step O resto fica dentro | `digits` é detalhe. Pode mudar de nome amanhã, e nenhum outro arquivo percebe.
  digits :dark
step O construtor também fica | Fora daqui ninguém cria um preço negativo ou sem conferir. É a porta do episódio 21, agora fechada.
  digits :ghost
  ctor :red
  . show no
:::
:::file Shop/Price.hs
:::
O nome do módulo segue a pasta: `Shop.Price` mora em `Shop/Price.hs`.

## Usar o módulo
<<<
:::code total
:::
---
:::run
Price.parse "12.50"
Price.parse "12.5"
fmap Price.render (Price.parse "3.05")
!Price.Price 100
:::
>>>
:::read
import Shop.Price (Price) | Traz só o nome citado.
import Shop.Price qualified as Price | Traz tudo, mas exige o prefixo: `Price.parse`.
import Data.List | Traz tudo sem prefixo. Evite: não dá para saber de onde veio cada nome.
:::
A combinação das duas primeiras é o costume: o tipo sem prefixo, as funções com.

## O projeto: cabal
O arquivo `.cabal` diz o que existe, do que depende e como testar.
:::scene 270 Três partes, uma depende da outra
cube lib 240 90 library
tag exe 90 210 executable :dark
tag test 390 210 test-suite :dark
arrow a 110,190 178,125
arrow b 370,190 302,125
text note 240 250 main só liga as peças
step A biblioteca tem as regras | Módulos puros, sem saber quem usa.
  lib :blue
step O programa e o teste usam a biblioteca | Os dois importam o mesmo código. O teste não precisa rodar o programa.
  exe :blue
  . test :blue
:::
<<<
:::file shop.cabal
:::
---
:::file test/Main.hs
:::
>>>
:::read
cabal build all | Compila tudo.
cabal run shop | Compila e roda o programa.
cabal test all | Roda os testes.
cabal repl | Abre o GHCi com o projeto carregado.
^>=1.5 | Aceita 1.5 e correções dela, não a 1.6.
:::

## O teste de propriedade
Em vez de um exemplo, uma regra para qualquer valor: *o que se lê se escreve de volta igual*. O Hedgehog gera cem textos, e quando acha uma falha procura o menor caso que ainda falha. É o melhor retorno por linha de teste que você vai escrever em Haskell.
