# Ordenar, com garantia de ponta a ponta
topic: Projeto final
> Um programa que lê preços de um arquivo e mostra em ordem. A função que ordena vem com um teorema: para *qualquer* lista, a saída está em ordem e tem os mesmos valores.

:::scene 290 Ordenar por inserção
tag a 90 50 990 :blue
tag b 200 50 300 :dark
tag c 320 50 1250 :dark
text n 240 125 resto já em ordem
tag d 160 200 300 :green
tag e 290 200 1250 :green
tag -f 230 255 990 :blue
arrow -g 230,234 230,205
step Separe o primeiro | O 990. O resto se ordena com a mesma função.
step Procure o lugar dele | 300 é menor: passa adiante. 1250 é maior: para antes dele.
  show f
  . show g
  . n = 300 ≤ 990 ≤ 1250
step Pronto | Um item a mais, e continua em ordem.
  f :green
  . n = 300, 990, 1250 :green
:::
<<<
:::code place;sort
:::
---
:::run
#eval place 990 [300, 1250]
#eval sort [990, 300, 1250]
#eval sort [3, 1, 3, 2]
#eval sort []
:::
>>>

## A especificação
O episódio 29 mostrou o que falta quando só se pede ordem. São duas condições:
<<<
:::code Sorted
:::
---
:::code sort_correct
:::
>>>
:::read
Pairwise (· ≤ ·) | Cada item é menor ou igual a *todos* os que vêm depois.
Perm | Mesmos itens, mesmas quantidades, em qualquer ordem.
:::

## Primeira metade: nada se perde
:::scene 250 `place_perm`
tag v 70 60 v :blue
tag x 150 60 x :dark
tag r 240 60 resto :dark
text n 240 160 v, x, resto
text m 240 210 quando v ≤ x, já acabou
step Se `v` cabe na frente | A saída é igual à entrada. `Perm.refl`.
step Se não, ele passa do `x` | A hipótese de indução cuida do resto.
  v @ 150 60
  x @ 70 60
  n = x, v, resto
  m = ih: resto com v
step Trocar dois vizinhos conta | `Perm.swap` diz que `x, v` e `v, x` têm os mesmos itens.
  n = mesmos itens :green
  m = ih.trans swap :green
:::
<<<
:::code place_perm
:::
---
:::code sort_perm
:::
>>>

## Segunda metade: fica em ordem
<<<
:::code place_sorted
:::
---
:::code sort_sorted
:::
:::read
smallest | O primeiro é menor ou igual a todos do resto.
restSorted | O resto está em ordem.
member | `other` é um dos itens que vêm depois.
omega | Fecha as comparações.
:::
>>>
No último caso, a prova usa `place_perm`: para saber que todos os itens do resto são maiores, é preciso saber *quais* são. As duas metades se ajudam.

## O programa
<<<
:::code main
:::
---
:::file prices.txt
:::
:::run
#eval main
#print axioms sort_correct
:::
>>>
A linha que não é número é contada, e não some em silêncio. No fim do arquivo, `#guard_msgs` fixa a lista de axiomas: se alguém deixar um `sorry`, o arquivo para de compilar.

## O balanço honesto
:::read
Provado | `sort` devolve uma permutação em ordem, para toda lista de `Nat`.
Testado | O `main`, com um arquivo pequeno.
Suposto | O núcleo e o compilador de Lean, o sistema de arquivos.
Não dito | O tempo. Inserção é lenta em listas grandes: cresce com o *quadrado* do tamanho.
:::
Um bom exercício: escreva um `mergeSort`, prove que cumpre a mesma especificação, e troque um pelo outro sem mexer no resto. A biblioteca já tem um, `List.mergeSort`, com as provas para comparar.

## O que você já sabe fazer
:::read
Programar | Funções, tipos, `Option`, `Except`, `do`, `IO`.
Enunciar | Escrever com precisão o que “certo” significa.
Provar | Implicação, casos, igualdade, existência, indução.
Automatizar | `simp`, `omega`, `decide`, `grind`.
Julgar | Saber o que a prova cobre e o que fica de fora.
:::
O próximo passo está no [roadmap](#roadmap).
