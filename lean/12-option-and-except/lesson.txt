# A falha também é um valor
topic: Option e Except
> `Option` diz que pode não haver resposta. `Except` diz também o motivo. Fazem o papel do `nil` e do mapa de erro do Clojure, com uma diferença: o compilador não deixa esquecer de conferir.

:::scene 250 `totalOf "cake" 2`
cube find 110 110 findPrice
cube mul 300 110 price * 2
arrow a 180,110 230,110
arrow b 370,110 400,110
tag name 110 25 "coffee" :blue
tag end 440 110 ? :dark
text note 240 215 some 1250
step Com `"coffee"`, há preço | `findPrice` devolve `some 1250`, e o valor segue.
  find :blue
step O próximo passo usa o valor | 1250 vezes 2.
  mul :blue
  . end = 2500
  . note = some 2500
step Com `"cake"`, para ali | `findPrice` devolve `none`. O segundo passo nem roda, e a resposta é `none`.
  name = "cake"
  find :red
  mul :ghost
  end = - :red
  . note = none
:::
<<<
:::code findPrice;totalOf
:::
---
:::run
#eval totalOf "coffee" 2
#eval totalOf "cake" 2
#check findPrice
#print Option
:::
>>>
:::read
let price ← findPrice name | Se houver valor, dá nome a ele. Se não, termina com `none`.
return x | Responde com `x` dentro de `some`. Digite `\l` para a seta.
:::

## Com o motivo
<<<
:::code Problem;parseQuantity
:::
---
:::code parseLine
:::
:::run
#eval parseLine "tea" "2"
#eval parseLine "tea" "two"
#eval parseLine "tea" "0"
#eval parseLine "" "two"
:::
>>>
:::read
Except Problem Nat | Ou um `Nat`, ou um `Problem`. O erro vem primeiro.
throw (.outOfRange value) | Termina aqui, com este motivo. Não é exceção: é um valor de retorno.
let some value := ... | Se vier `none`, faz o que está depois da barra, aqui o `throw`.
:::

## Muitos itens de uma vez
:::scene 220 `["1", "x", "3"].mapM parseQuantity`
tag a 90 60 "1"
tag b 240 60 "x"
tag c 390 60 "3"
text -ra 90 130 1
text -rb 240 130 erro
text r 240 185 juntando...
step O primeiro passa | Vira o número 1.
  a :green
  . show ra
step O segundo falha | A lista inteira vira um erro, com o motivo do primeiro que falhou.
  b :red
  . show rb
  . r = notANumber "x"
step O terceiro nem é visto | Para juntar todos os erros, use outra estratégia, como a do episódio 19 de Clojure.
  c :ghost
:::
:::run
#eval ["1", "2"].mapM parseQuantity
#eval ["1", "x", "3"].mapM parseQuantity
#eval ["1", "x", "3"].filterMap String.toNat?
:::

## Usar o resultado
:::ways
Com valor padrão | Para `Option`. | - | #eval (findPrice "cake").getD 0
Tentar outro | O segundo só é calculado se o primeiro faltar. | - | #eval findPrice "cake" <|> findPrice "tea"
Mudar o de dentro | A ausência continua ausência. | - | #eval (findPrice "tea").map (· + 100)
Perguntar | Só se o valor não interessa. | - | #eval (findPrice "tea").isSome
:::
Para tratar os dois casos com calma, use `match`. É o jeito mais claro quando cada lado faz uma coisa diferente:
:::run
#eval match findPrice "tea" with
  | some price => s!"costs {price}"
  | none => "not for sale"
:::

## Terceira opção: provar que não falha
`Option` empurra a dúvida para quem chama. Em Lean existe outra saída: exigir a prova como argumento, e a falha deixa de ser possível. É o que `stock[1]` faz no episódio 05, e o episódio 27 mostra como fazer nas suas funções.
