# Vários valores embrulhados, uma função
topic: Applicative e traverse
> `fmap` resolve quando há uma caixa. E quando a função precisa de dois valores, cada um na sua caixa? É para isso que existe `<*>`.

:::scene 270 `(+) <$> Just 2 <*> Just 3`
cube f 100 120 (+) | espera dois
frame a 230 40 100 80 Just
tag two 280 80 2
frame b 230 170 100 80 Just
tag three 280 210 3
frame r 370 105 90 80 resultado
tag -out 415 145 5 :blue
arrow x 226,80 160,105
arrow y 226,210 172,150
step Dois valores, duas caixas | A função `(+)` quer dois números comuns.
step O primeiro entra com `<$>` | Fica uma função dentro de `Just`, esperando o segundo número.
  a :blue
  . f = (2 +)
step O segundo entra com `<*>` | Função na caixa, valor na caixa. O resultado sai na caixa.
  b :blue
  . f = 2 + 3
  . show out
step Faltou um? | Se qualquer lado for `Nothing`, o resultado é `Nothing`.
  three = - :ghost
  b :ghost
  f = (2 +)
  . out = - :ghost
:::
:::run
(+) <$> Just 2 <*> Just 3
(+) <$> Just 2 <*> Nothing
(,) <$> [1, 2] <*> "ab"
pure 5 :: Maybe Int
:::
:::read
pure x | Põe um valor comum na caixa mais simples possível.
f <$> a <*> b <*> c | Chama `f` com três argumentos que estão em caixas.
a *> b, a <* b | Faz os dois e fica com o resultado de um lado só.
:::
Na lista, `<*>` combina todos com todos: é a compreensão com dois geradores do episódio 12.

## Mostrar todos os erros de um formulário
`Either` para no primeiro problema. Num formulário, a pessoa quer ver todos. As verificações não dependem uma da outra, então dá para rodar todas e juntar.
<<<
:::code Checked;instance Applicative Checked
:::
---
:::code product'
:::
:::run
product' "tea" 300
product' "" 300
product' "" 0
:::
>>>
:::scene 230 Os problemas se somam
cube n 100 115 "" | checkName
cube p 380 115 0 | checkPrice
tag -a 100 25 MissingName :red
tag -b 380 25 BadPrice :red
frame out 165 75 150 95 Failed
text -x 240 102 Missing... :red
text -y 240 142 BadPrice :red
step Dois campos ruins | Nome vazio e preço zero. Cada verificação roda por conta própria.
  show a
  . show b
step O `<*>` junta as duas listas | Nenhum problema se perde.
  show x
  . show y
:::

## `traverse`: conferir uma lista inteira
`map checkPrice` daria uma lista de resultados soltos. `traverse` vira do avesso: um resultado só, com a lista dentro.
:::run
map checkPrice [300, 500]
traverse checkPrice [300, 500]
traverse checkPrice [300, 0, 500, -1]
sequenceA [Just 1, Just 2]
:::
:::read
traverse :: ... (a -> f b) -> [a] -> f [b] | Aplica a verificação em cada item e junta tudo numa caixa.
sequenceA :: ... [f a] -> f [a] | O mesmo, quando os itens já estão em caixas.
:::

## Quando usar cada um
:::ways
`<$>` | Uma caixa só. | - | negate <$> Just 5
`<*>` | Várias caixas *independentes*. | - | max <$> Just 5 <*> Just 9
`traverse` | Uma lista de coisas que podem falhar. | - | traverse (\n -> if n > 0 then Just n else Nothing) [1, 2]
`>>=` | O próximo passo *depende* do valor anterior. Episódio 27. | - | Just 5 >>= (\n -> if n > 0 then Just n else Nothing)
:::
