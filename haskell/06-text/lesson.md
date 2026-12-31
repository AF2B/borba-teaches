# Texto tem dois tipos, e cada um tem sua hora
topic: Texto
> `String` é uma lista de letras: ótima para aprender, cara para dados. `Text` é um bloco compacto: é o que se usa em programa de verdade.

:::scene 310 A mesma palavra na memória
text s 60 30 String
tag a 60 80 'c'
tag b 170 80 'a'
tag c 280 80 'f'
tag d 390 80 'e'
arrow x 90,80 138,80
arrow y 200,80 248,80
arrow z 310,80 358,80
text -k 240 130 4 células de 24 bytes :ghost
text t 48 190 Text
frame block 100 212 280 60
text -bytes 240 242 c a f e
text -n 240 290 4 bytes de letras :ghost
step `String` é uma corrente | Cada letra ocupa uma célula de lista. Em 64 bits, são três palavras de 8 bytes por letra.
  show k
step `Text` é um bloco | As letras ficam lado a lado, em UTF-8. Uma letra simples ocupa 1 byte.
  show bytes
  . show n
step O que isso muda | Menos memória e leitura em sequência, que o processador faz rápido. Num arquivo de 100 MB, a diferença decide se cabe na memória.
:::

## `String` é lista
Tudo do episódio 05 funciona nela, porque `String` é só outro nome para `[Char]`.
:::run
:info String
'c' : "afe"
"black " ++ "coffee"
length "coffee"
reverse "abc"
:::

## `Text` tem as próprias funções
Elas vivem no módulo `Data.Text`. O `qualified as Text` obriga a escrever `Text.` na frente e evita confusão com as funções de lista.
<<<
:::code slug;isCode
:::
---
:::run
:set -XOverloadedStrings
slug "  Strong Black Coffee "
isCode "00123"
Text.splitOn "," "a,b,c"
Text.length "café"
:::
>>>
:::read
{-# LANGUAGE OverloadedStrings #-} | Faz as aspas valerem também como `Text`. Vai na primeira linha do arquivo.
import Data.Text (Text) | Traz só o nome do tipo.
import Data.Text qualified as Text | Traz as funções, com o prefixo `Text.`.
a <> b | Emenda dois textos. Funciona com `String` e com `Text`.
:::

## Passar de um para o outro
:::ways
De `String` para `Text` | Empacota a corrente num bloco. | - | Text.pack (shout "hi")
De `Text` para `String` | Desempacota. Só quando uma função antiga pedir. | - | Text.unpack (slug "Big Sale")
De valor para texto | `show` devolve `String`; `Text.show` devolve `Text`. | summary | summary 3
De texto para número | Pode falhar, e a falha aparece no resultado. Os episódios 19 e 20 explicam. | - | reads "42" :: [(Int, String)]
:::

## Uma armadilha: `show` num texto
`show` escreve o valor como ele apareceria no código, com aspas e com os acentos trocados por números. Para exibir a uma pessoa, use `putStrLn`.
:::run
print "café"
putStrLn "café"
:::
