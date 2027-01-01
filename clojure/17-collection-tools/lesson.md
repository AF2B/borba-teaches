# A pergunta já tem uma função
topic: Ferramentas de coleção
> Agrupar, contar, ordenar, combinar, dividir em blocos: antes de escrever um `reduce`, veja se a função pronta já existe. Quase sempre existe.

:::scene 290 `(group-by :city sales)`
tag a 90 50 Recife 1250 :dark
tag b 90 110 Natal 300 :dark
tag c 90 170 Recife 990 :dark
tag d 90 230 Belém 700 :dark
frame -r 280 45 180 60 "Recife"
frame -n 280 135 180 50 "Natal"
frame -e 280 215 180 50 "Belém"
text -r1 325 78 1250
text -r2 410 78 990
text -n1 370 163 300
text -e1 370 243 700
step Quatro vendas soltas | Cada uma tem uma cidade.
step Cada cidade vira uma chave | A função `:city` diz em qual grupo o item entra.
  show r n e
step Os itens vão para o seu grupo | O resultado é um mapa de cidade para vetor de vendas.
  a :blue
  c :blue
  show r1 r2 n1 e1
:::
<<<
:::code total-by-city;ranking
:::
---
:::run
(group-by even? [1 2 3 4 5])
(total-by-city sales)
(ranking sales)
:::
>>>
Duas linhas responderam “quanto cada cidade vendeu, da maior para a menor”.

## Contar, ordenar, separar
:::ways
Contar iguais | Um mapa de valor para quantidade. | - | (frequencies [:tea :coffee :tea])
Ordenar por um critério | Com `>` na frente da coleção, do maior para o menor. | - | (sort-by count > ["tea" "coffee" "bread"])
Ordenar por dois | O vetor compara o primeiro; empatou, o segundo. | - | (sort-by (juxt count identity) ["tea" "ham" "coffee"])
Maior por critério | `min-key` é o contrário. | - | (apply max-key :cents sales)
Em blocos | O último pode vir menor. | - | (partition-all 2 [1 2 3 4 5])
Quando o critério muda | Cada mudança abre um grupo novo. | - | (partition-by odd? [1 3 2 4 5])
Dividir em dois | Os que passam e os que não. | - | ((juxt filter remove) even? [1 2 3 4])
Tirar repetidos | Mantém a primeira aparição. | - | (distinct [3 1 3 2 1])
Transformar e pular os `nil` | `map` e `filter` de uma vez. | - | (keep parse-long ["10" "ten" "30"])
Um item, vários resultados | Transforma e emenda. | - | (mapcat #(repeat % %) [1 2 3])
Com a posição | O índice começa em zero. | numbered | (numbered ["tea" "coffee"])
:::

## `for`: descreva a coleção que você quer
Não é o laço de outras linguagens. É uma descrição: “um par, para cada tamanho e cada bebida, quando a combinação existe”.
:::scene 260 Dois geradores
tag s 90 60 :small :blue
tag l 90 130 :large :dark
tag -a 350 45 :small :espresso :dark
tag -b 350 95 :small :latte :dark
tag -c 350 145 :large :espresso :ghost
tag -d 350 195 :large :latte :dark
text t 90 220 size
step O primeiro gerador anda devagar | `size` fica em `:small`.
step O segundo anda inteiro para cada um | `drink` passa por todas as bebidas.
  show a b
step `size` avança e tudo se repete | Agora com `:large`.
  s :dark
  l :blue
  show c d
step `:when` descarta | Espresso grande não existe no cardápio.
  c :red
  . hide c
:::
<<<
:::code menu
:::
---
:::run
(menu [:small :large] [:espresso :latte])
(for [n (range 1 7) :let [square (* n n)] :when (even? n)] square)
(for [n [1 2 3]] (* 10 n))
:::
>>>
:::read
:when | Pula os que não passam.
:while | Para aquele gerador no primeiro que não passa.
:let | Dá nome a um valor no meio do caminho.
doseq | A mesma escrita, mas para efeitos, como imprimir. Devolve `nil`.
:::
Com um gerador só e sem filtro, prefira `map`.

## Como descobrir uma função
Você não precisa decorar. Precisa saber perguntar.
<<<
:::run
(doc partition-all)
:::
---
:::run
(apropos "partition")
:::
>>>
:::read
(doc nome) | A descrição de uma função.
(source nome) | O código dela. Ler o do `frequencies` ensina bastante.
(apropos "texto") | Todos os nomes que contêm o texto.
:::
E há a [lista oficial, por assunto](https://clojure.org/api/cheatsheet).
