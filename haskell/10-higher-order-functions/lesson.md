# Função também é valor
topic: Funções que recebem funções
> Uma função pode entrar noutra função como qualquer número. Assim você escreve *o que* fazer com cada item, e a repetição fica por conta de quem já sabe repetir.

:::scene 280 `map (* 2) [1250, 300, 990]`
tag f 240 40 (* 2) :blue
text t 60 95 entra
text u 60 235 sai
tag a 140 95 1250
tag b 270 95 300
tag c 400 95 990
tag -x 140 235 2500 :blue
tag -y 270 235 600 :blue
tag -z 400 235 1980 :blue
arrow one 140,115 140,213
arrow two 270,115 270,213
arrow three 400,115 400,213
step A lista e a função | `map` recebe as duas coisas. A função é só mais um argumento.
step Aplica em cada item | A mesma função passa por todos, um por um.
  show x
  . show y
step Sai uma lista nova | Mesmo tamanho, valores trocados. A lista original não mudou.
  show z
:::
:::run
map (* 2) prices
filter (< 1000) prices
zipWith (*) prices [1, 2, 3]
:::

## As três que resolvem quase tudo
:::read
map :: (a -> b) -> [a] -> [b] | Troca cada item. O tamanho não muda.
filter :: (a -> Bool) -> [a] -> [a] | Escolhe itens. Os valores não mudam.
zipWith :: (a -> b -> c) -> [a] -> [b] -> [c] | Combina duas listas, item com item.
:::
O parêntese em `(a -> b)` avisa que ali entra uma função. As letras `a` e `b` querem dizer “qualquer tipo”, assunto do episódio 18.

## Sem mágica: são recursões que você já sabe escrever
<<<
:::code transform
:::
---
:::code keep
:::
>>>

## Jeitos de passar uma função
:::ways
Pelo nome | Quando ela já existe. | - | map negate prices
Operador pela metade | `(* 2)` é “vezes 2”. `(< 1000)` é “menor que 1000”. | - | filter (> 500) prices
Lambda | Quando é curta e só serve ali. | - | map (\price -> price - price `div` 10) prices
Função com argumento faltando | `atMost 1000` ainda espera o valor. | atMost | filter (atMost 1000) prices
Função que usa outra | Você também pode escrever as suas. | twice | twice (+ 3) 10
:::

## Por baixo dos panos: a função que lembra
:::scene 210 `atMost 1000` na memória
cube f 110 100 atMost 1000 | função
tag -limit 320 60 limit = 1000 :blue
tag -code 320 140 value <= limit :dark
arrow -one 185,75 236,62
arrow -two 185,120 220,138
step Faltou um argumento | `atMost` pede dois valores e recebeu um. O resultado é uma função.
step Ela guarda o que já recebeu | Na memória fica um objeto com o código e o valor 1000. O nome técnico é *closure*.
  show limit one
  . show code two
step E pode ser usada muitas vezes | `filter` chama esse mesmo objeto para cada preço da lista.
:::
Passar função custa pouco: é passar o endereço desse objeto.
