# Reconhecer a forma e já pegar as partes
topic: Casamento de padrões
> Em vez de perguntar “está vazia?” e depois buscar o primeiro item, você desenha a forma esperada. Se o valor tem aquela forma, as partes já vêm com nome.

:::scene 280 `summary ["ana", "bia", "caio"]`
tag v 240 30 ["ana","bia","caio"]
text p1 120 85 []
text p2 120 130 [only]
text p3 120 175 [one, other]
text p4 120 220 (first : rest)
text -n1 330 85 tem itens :red
text -n2 330 130 tem mais de 1 :red
text -n3 330 175 tem mais de 2 :red
tag -f 270 220 "ana" :blue
tag -r 400 220 2 itens :blue
text -fn 270 256 first :ghost
text -rn 400 256 rest :ghost
step As formas são testadas de cima para baixo | A primeira que combina com o valor vence.
step Três não combinam | Vazia, com um item, com dois itens: a lista tem três.
  show n1
  . show n2 n3
step A última combina | `first : rest` serve para qualquer lista com pelo menos um item.
  p4 :green
step As partes ganham nome | `first` é `"ana"` e `rest` é o resto da lista. Não foi preciso chamar nenhuma função para separar.
  show f fn
  . show r rn
:::
<<<
:::code summary
:::
---
:::run
summary []
summary ["ana"]
summary ["ana", "bia", "caio"]
:::
>>>

## As formas que você pode desenhar
:::read
0, 'a', "yes" | Um valor exato.
n | Qualquer valor, e ele ganha o nome `n`.
_ | Qualquer valor, sem nome: você não vai usar.
(a, b) | Um par, já separado.
[a, b] | Uma lista com exatamente dois itens.
first : rest | Uma lista com pelo menos um item.
whole@(first : _) | O valor inteiro com um nome, e as partes também.
:::
:::ways
Separar um par | O padrão vai direto no parâmetro. | lineTotal | lineTotal (300, 4)
Todo e partes | O `@` evita montar de novo o que você já tinha. | echoFirst | echoFirst "hey"
Forma com condição | Guardas entram depois do padrão. | sign | sign (-2, "balance")
:::

## Esqueceu um caso? O compilador conta
Com os avisos ligados (`-Wall`), o GHC lista exatamente a forma que ficou de fora. Isso se chama *exaustividade*.
:::run
:set -Wall -Werror=incomplete-patterns
!firstOf (x : _) = x
:set -w
:::
Sem o aviso, o programa compila e cai quando a lista vazia aparece. É o que acontece com `head`.

## Por baixo dos panos: só olha o necessário
:::scene 200 Casar é abrir a promessa, até onde precisa
tag v 90 60 lista :dark
arrow a 134,60 186,60
cube cell 250 100 ? :dark
arrow b 324,80 336,60
arrow c 324,120 372,140
tag -h 420 60 1 `div` 0 :ghost
tag -t 420 140 resto :ghost
step O valor é uma promessa | Para saber qual forma ele tem, o Haskell calcula só até a primeira célula.
step Tem a forma `x : resto` | Agora ele sabe que a lista não é vazia. O conteúdo continua sem calcular.
  cell = x : resto :white
  h @ 405 60
step Por isso isto funciona | `null` só pergunta se existe célula. A divisão por zero, lá dentro, nunca roda.
:::
:::run
null [1 `div` (0 :: Int)]
:::
