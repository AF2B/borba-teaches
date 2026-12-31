# A falha também é um valor, com motivo
topic: Either
> `Either` devolve uma de duas coisas: `Right` com o resultado ou `Left` com o problema. Quem chama vê no tipo que pode falhar, e como.

:::scene 270 `parseLine "tea" "two"`
pipe one 0,80 65,80
pipe two 175,80 265,80
pipe three 375,80 480,80
cube name 120 78 nome
cube quantity 320 78 quantidade
pipe down 320,140 320,235 170,235
tag -v 0 0 ok
tag -bad 0 0 NotANumber "two" :red
text -left 170 195 Left :red
step O nome passa | `checkName "tea"` devolve `Right "tea"`. O trilho de cima é o do sucesso.
  v >> one
  . v >> two
step A quantidade falha | `"two"` não é número. O valor muda de trilho.
  quantity :red
  . bad > down
step Ninguém mais roda | O problema vai direto até o fim, com o motivo dentro.
  show left
:::
<<<
:::code Problem;parseLine
:::
---
:::run
parseLine "tea" "2"
parseLine "tea" "two"
parseLine "" "two"
:::
>>>
Com o nome vazio *e* a quantidade errada, só o primeiro problema aparece: a leitura para nele.

## Como ler o `do`
:::read
name <- checkName nameText | Se der `Right`, abre e chama de `name`. Se der `Left`, a função inteira devolve esse `Left`.
pure (Line name quantity) | Embrulha o resultado final em `Right`.
Either Problem Line | O tipo do problema vem à esquerda, o do sucesso à direita.
:::
O `do` é o mesmo `>>=` do episódio anterior, com escrita mais limpa. O episódio 27 mostra a tradução exata.

## Um tipo para o problema, não um texto
<<<
:::code explain
:::
---
Com um tipo fechado, o programa decide pelo caso: tentar de novo, avisar, ignorar. O texto para a pessoa sai num lugar só. Se surgir um problema novo, o `case` acusa o caso que faltou.
Comparar mensagens de texto para saber o que houve quebra na primeira mudança de redação.
>>>
:::ways
Resolver os dois lados de uma vez | `either` recebe uma função para cada lado. | - | either explain show (parseLine "" "2")
Mudar só o sucesso | `fmap` não toca no `Left`. | - | fmap (\(Line name _) -> name) (parseLine "tea" "2")
Conferir uma lista | `traverse` devolve todos os resultados ou o primeiro problema. | - | traverse checkQuantity ["1", "2", "x"]
Separar sucessos e falhas | `partitionEithers`, do módulo `Data.Either`, guarda os dois. | - | Data.Either.partitionEithers (map checkQuantity ["1", "x", "2"])
:::

## `Maybe`, `Either` ou exceção
:::read
Maybe | Só existe um motivo óbvio para faltar. Procurar numa lista, por exemplo.
Either | Há mais de um motivo, ou alguém precisa saber qual foi.
Exceção | Falha do mundo de fora (arquivo, rede) ou defeito do programa. Aparece no episódio 26.
:::

## Confira antes de converter
`checkQuantity` limita o texto a 3 dígitos antes de aceitar. Sem limite, um número gigante daria a volta no `Int`, em silêncio, e poderia parecer válido.
:::run
checkQuantity "18446744073709551617"
read "18446744073709551617" :: Int
:::
