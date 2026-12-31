# Texto é um bloco de bytes com regras
topic: Texto
> Em Lean, `String` já é o tipo compacto: UTF-8 lado a lado, como o `Text` do Haskell. Para olhar letra por letra, converta para lista.

:::scene 250 `"café"` tem 4 letras e 5 bytes
frame block 60 70 360 60 na memória
tag a 100 100 c :blue
tag b 170 100 a :blue
tag c 240 100 f :blue
tag d 310 100 C3 :green
tag e 380 100 A9 :green
text n 240 180 "café"
text -m 240 220 length 4, utf8ByteSize 5
step Letras simples ocupam 1 byte | `c`, `a` e `f` cabem em um byte cada.
step O `é` ocupa 2 | Os bytes C3 e A9, juntos, são uma letra só.
  d :red
  e :red
step Por isso há duas contagens | `length` conta letras e precisa percorrer o texto. `utf8ByteSize` responde na hora.
  show m
:::
:::run
#eval "café".length
#eval "café".utf8ByteSize
#eval "café".toList
#eval String.ofList ['o', 'k']
:::
Não existe acesso por índice com número: a terceira letra não tem lugar fixo.

## Montar texto
<<<
:::code greeting;path
:::
---
:::run
#eval greeting "Ana" 3
#eval "black " ++ "coffee"
#eval path ["home", "docs"]
#eval toString 42 ++ "!"
:::
>>>
Dentro de `s!"..."`, o que está entre chaves é código. Vale qualquer tipo que saiba virar texto, pela classe `ToString`.

## Desmontar texto
:::ways
Separar | Devolve uma lista com os pedaços. | - | #eval "a,b,c".splitOn ","
Trocar cada letra | `map` recebe uma função de `Char` para `Char`. | shout | #eval shout "hello"
Perguntar sobre todas | Combine com `isEmpty`: num texto vazio, `all` responde `true`. | isCode | #eval isCode ""
Começo e fim | Respondem `Bool`. | - | #eval "readme.md".endsWith ".md"
Ler um número | `Option`, porque pode não ser número. | - | #eval ("42".toNat?, "4x".toNat?)
:::

## `Char` é um número com regra
:::run
#eval 'A'.toNat
#eval Char.ofNat 97
#eval 'a'.isAlpha
#eval 'z' > 'a'
#print Char
:::
O tipo `Char` guarda um número de 32 bits *e uma prova* de que ele é um caractere válido. A prova é apagada ao compilar, como no episódio 04.

:::scene 200 O que há dentro de um `Char`
frame ch 60 50 360 100 Char
tag v 150 100 97 :blue
tag p 303 100 prova: é válido :green
text t 240 175 'a'
step Um número | 97 é o código da letra `a` na tabela Unicode.
step E uma garantia | Sem a prova, não se constrói o valor. Um `Char` inválido não existe.
  p :blue
  v :white
:::
