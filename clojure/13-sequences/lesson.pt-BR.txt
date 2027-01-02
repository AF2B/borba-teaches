# Uma interface para percorrer tudo
topic: Sequências
> Vetor, lista, mapa, conjunto, texto, arquivo: todos viram uma *sequência*, com um primeiro e um resto. Por isso as mesmas funções servem para todos.

:::scene 300 Três coleções, a mesma forma
tag v 80 50 [1 2 3] :dark
tag m 80 130 {:a 1} :dark
tag s 80 210 "abc" :dark
cube seq 245 128 seq
arrow x 136,50 186,92
arrow y 136,130 186,130
arrow z 120,210 186,168
frame out 335 60 130 140 sequência
text f 400 95 first
text r 400 160 rest
text t 240 275 depois daqui, tudo é igual
step Cada coleção é guardada do seu jeito | Árvore, tabela, bloco de letras.
step `seq` dá um jeito comum de andar | Devolve algo que responde a duas perguntas.
  seq :blue
  . out :white
step `first` e `rest` | Quem é o primeiro? O que vem depois? Com isso se escreve `map`, `filter`, `take` e as outras cem.
  f :green
  . r :green
:::
:::run
(first [1 2 3])
(rest [1 2 3])
(seq {:a 1, :b 2})
(seq "abc")
(first #{7})
:::
Um mapa, visto como sequência, é uma fila de pares `[chave valor]`.

## Vazio é `nil`
`seq` de uma coleção vazia devolve `nil`, e `nil` é falso no `if`. Daí o costume de perguntar “tem algo aqui?” com `seq`:
<<<
:::code describe
:::
---
:::run
(seq [])
(describe [1 2 3])
(describe [])
(describe nil)
:::
>>>
`if-let` dá nome ao valor e já testa se ele existe. E repare que `nil` se comporta como coleção vazia: `(first nil)` é `nil`, `(count nil)` é 0.
:::read
rest | O resto, sempre uma sequência. Vazia quando acabou: `()`.
next | O resto, ou `nil` quando acabou. Equivale a `(seq (rest x))`.
cons | Põe um item na frente de uma sequência.
:::
:::run
[(rest [1]) (next [1])]
(cons 0 [1 2])
:::

## As funções que valem decorar
:::ways
Pegar ou pular | Por quantidade. | - | [(take 2 [1 2 3 4]) (drop 2 [1 2 3 4])]
Enquanto vale | Para no primeiro que falha. | - | [(take-while pos? [3 1 -1 2]) (drop-while pos? [3 1 -1 2])]
Ordenar | `sort-by` ordena por um critério. | - | (sort-by count ["bread" "tea" "coffee"])
Juntar | Uma depois da outra. | - | (concat [1 2] [3] [4 5])
Achar um | O primeiro resultado que não seja `nil` nem `false`. | - | (some #(when (> % 2) %) [1 2 3 4])
Todos passam? | `not-any?` e `not-every?` completam. | - | (every? pos? [1 2 3])
Cada um com o próximo | `map` com a coleção e ela mesma adiantada. | pairs | (pairs [1 2 3 4])
:::
<<<
Com peças pequenas se responde muita coisa:
:::code rising?
:::
---
:::run
(rising? [1 2 3])
(rising? [1 3 2])
(rising? [])
:::
>>>
A coleção vazia dá `true`: não há nenhum par fora de ordem.

## Entrou vetor, saiu sequência
:::scene 220 O tipo muda no caminho
tag v 70 100 [1 2 3] :dark
cube f 230 98 map inc
tag -s 390 100 (2 3 4) :blue
arrow a 126,100 168,100
arrow -b 292,100 332,100
tag -back 390 185 [2 3 4] :green
text -w 170 185 mapv, ou into []
step Um vetor entra | Ele tem acesso por posição e cresce no fim.
step Sai uma sequência | Ela serve para percorrer. `conj` nela põe na *frente*.
  show s b
step Precisa de um vetor? | `mapv` e `filterv` já devolvem vetor. `into` converte para a coleção que você quiser.
  show back
  . show w
:::
:::run
(conj (map inc [1 2 3]) 0)
(conj (mapv inc [1 2 3]) 0)
(into #{} (map inc [1 1 2]))
:::
Esse é um engano comum: fazer `conj` no resultado de um `map` esperando o fim e achar o item no começo.
