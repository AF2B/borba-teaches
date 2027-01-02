# Função também é valor
topic: Funções que recebem funções
> Uma função pode entrar noutra como qualquer número. Assim você escreve *o que* fazer com cada item, e a repetição fica por conta de quem já sabe repetir.

:::scene 280 `(map #(* 2 %) [1250 300 990])`
tag a 70 60 1250 :dark
tag b 70 130 300 :dark
tag c 70 200 990 :dark
cube f 240 128 (* 2 %)
arrow x 106,60 178,92
arrow y 100,130 178,130
arrow z 100,200 178,168
tag -p 410 60 2500 :blue
tag -q 410 130 600 :blue
tag -r 410 200 1980 :blue
text t 240 255 três itens entram
step A coleção e a função | `map` recebe as duas coisas. A função é só mais um argumento.
step Aplica em cada item | A mesma função passa por todos.
  f :blue
  . show p q r
step Sai uma sequência nova | Mesmo tamanho, valores trocados. O vetor original não mudou.
  f :white
  t = três itens saem
:::
:::run
(map #(* 2 %) prices)
(filter #(< % 1000) prices)
(reduce + prices)
:::

## As três que resolvem quase tudo
:::read
(map f itens) | Troca cada item. A quantidade não muda.
(filter f? itens) | Escolhe itens. Os valores não mudam.
(reduce f itens) | Junta todos num valor só. É o episódio 15.
:::
<<<
`map` também anda em duas coleções ao mesmo tempo, e para quando a menor acaba:
:::run
(map + [1 2 3] [10 20 30])
(map vector [:a :b] [1 2 3])
:::
---
E aceita tudo o que se comporta como função, inclusive keyword, mapa e conjunto:
:::run
(map :name [{:name "Ana"} {:name "Bia"}])
(filter #{:tea} [:tea :bread :tea])
(map {1 "um", 2 "dois"} [2 1])
:::
>>>

## Sem mágica: você já saberia escrever
<<<
:::code transform
:::
---
:::code keep-only
:::
>>>
São versões de estudo. As de verdade têm cuidados a mais, que aparecem nos próximos episódios.

## Jeitos de passar uma função
:::ways
Pelo nome | Quando ela já existe. | - | (map inc prices)
Atalho `#()` | Curta, com `%` no lugar do argumento. Com dois, `%1` e `%2`. | - | (map #(- %) prices)
`fn` com nome no parâmetro | Quando o corpo merece um nome. | - | (map (fn [price] (quot price 10)) prices)
Função que devolve função | `at-most` monta a regra a partir do limite. | at-most | (filter (at-most 1000) prices)
Função que usa a sua | Você também pode receber funções. | apply-twice | (apply-twice inc 10)
Lista de argumentos | `apply` abre a coleção e entrega item por item. | - | (apply max prices)
:::

## Por baixo dos panos: a função que lembra
:::scene 220 `(at-most 1000)` na memória
frame mem 250 50 210 100 objeto na memória
cube make 110 108 at-most
tag code 305 100 código :dark
tag env 405 100 1000 :dark
arrow a 170,100 246,100
text t 240 195 o limite vai junto
step `at-most` devolve uma função nova | O corpo dela usa `limit`, que nem é parâmetro dela.
step Ela guarda o que usa de fora | Na memória fica um objeto com o código e o valor 1000. O nome técnico é *closure*.
  mem :white
  . env :blue
step E pode ser usada muitas vezes | `filter` chama esse mesmo objeto para cada preço.
  t = um objeto, muitas chamadas
:::
Toda função do Clojure é um objeto Java com um método `invoke`. Passar uma função é passar o endereço desse objeto, e custa quase nada.
:::run
(ifn? inc)
(map ifn? [inc :a {} #{} [] 42])
:::
`ifn?` pergunta “dá para chamar isto?”. Dá para quase tudo, menos o número.
