# Um número com significado é outro tipo
topic: Newtype e construtor fechado
> Preço, quantidade e porcentagem são números, mas somar um com outro é erro. `newtype` cria tipos diferentes sem custo quando o programa roda.

:::scene 260 `split :: Percent -> Cents -> ...`
cube f 330 125 split | pede os dois na ordem
tag rate 90 80 Percent 10 :dark
tag price 90 170 Cents 999 :dark
arrow a 162,80 268,105
arrow b 162,170 268,145
text -no 90 225 não compila :red
step Dois números com nomes diferentes | Por dentro, ambos são `Integer`. Para o compilador, são tipos distintos.
step Trocou a ordem? | `split (Cents 999) (Percent 10)` é recusado. Com dois `Integer`, compilaria e daria um valor errado.
  rate = Cents 999 :red
  price = Percent 10 :red
  . show no
step Na ordem certa | A conta sai como você queria.
  hide no
  rate = Percent 10 :green
  price = Cents 999 :green
:::
<<<
:::code Cents;Percent
:::
---
:::run
add (Cents 1250) (Cents 300)
!add (Cents 1250) (Percent 10)
!Cents 1250 + 300
:::
>>>
Nem o `+` funciona sozinho, e isso é bom: você decide quais contas fazem sentido para dinheiro.

## Uma porta só para entrar
O tipo pode garantir uma regra. A função `percent` confere, e só ela cria um `Percent`.
:::scene 240 Validar uma vez, confiar depois
pipe in 0,108 115,108
cube door 170 106 percent | confere
frame safe 290 50 170 120 Percent
tag -good 0 0 10
tag -bad 0 0 130 :red
tag -inside 375 110 10 :green
text -out 375 205 130 ficou fora :red
step Chega 10 | Está entre 0 e 100.
  good >> in
  . show inside
step Chega 130 | Fora da faixa. A resposta é `Nothing`, e nenhum `Percent` nasce.
  bad >> in
  . show out
step Lá dentro, ninguém confere de novo | `split` recebe um `Percent`. O tipo já garante que ele vale de 0 a 100.
  inside :blue
:::
<<<
:::code percent;split
:::
---
:::run
percent 10
percent 130
fmap (\rate -> split rate (Cents 999)) (percent 10)
:::
>>>
Repare em `split`: calcula o desconto e obtém o resto *por subtração*. Calcular os dois lados com arredondamento poderia perder um centavo.

## Como fechar a porta de verdade
Dentro do arquivo, o construtor `Percent` ainda é visível. Quem protege é a lista de exportação do módulo:
:::read
module Percent (Percent, percent) | Exporta o tipo e a função. O construtor fica escondido.
module Percent (Percent (..), percent) | O `(..)` exporta o construtor junto, e a garantia acaba.
:::
O episódio 28 monta módulos completos.

## `type`, `newtype` ou `data`
:::ways
`type` | Só um apelido. Ajuda a ler, não impede engano. | Name | greet "Ana"
`newtype` | Um construtor com um campo. Tipo novo, custo zero. | Cents
`data` | Vários casos ou vários campos. | - | data Point = Point Int Int
:::
:::run
:type greet
greet (reverse "anA")
:::
`greet` aceita qualquer `String`, porque `Name` *é* `String`.

## Por baixo dos panos
O `newtype` existe até a compilação terminar. No programa pronto, um `Cents` é o próprio `Integer`: sem objeto a mais, sem endereço a mais. Um `data` com um campo teria os dois.
