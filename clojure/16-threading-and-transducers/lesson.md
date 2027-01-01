# O cano entre as funções
topic: Encadear passos
> Chamadas dentro de chamadas se leem de dentro para fora. As setas `->` e `->>` colocam os passos na ordem em que acontecem, um por linha.

:::scene 250 `long-words`
pipe line 0,110 480,110
cube a 110 108 split
cube b 240 108 filter
cube c 370 108 count
tag v 110 220 texto :dark
step Entra um texto | `"strong black coffee now"` chega ao primeiro passo.
step `split` separa | Saem quatro palavras.
  a :blue
  . v @ 240 220
  . v = 4 palavras
step `filter` escolhe | Ficam as que têm mais de 4 letras: três.
  a :white
  b :blue
  . v @ 370 220
  . v = 3 palavras
step `count` conta | Sai o número 3.
  b :white
  c :blue
  . v = 3 :green
:::
<<<
Com a seta:
:::code long-words
:::
---
Sem a seta:
:::code long-words-inside-out
:::
>>>
:::run
(long-words "strong black coffee now")
(long-words-inside-out "strong black coffee now")
:::

## Duas setas, dois lugares
A diferença é *onde* o resultado entra no próximo passo.
:::read
-> | Entra como *primeiro* argumento. Para mapas e textos: `assoc`, `update`, `str/replace`.
->> | Entra como *último* argumento. Para sequências: `map`, `filter`, `reduce`.
:::
<<<
:::code ship
:::
---
:::run
(ship {:total 1000, :draft? true})
(macroexpand-1 '(-> 5 (- 3) (* 2)))
(macroexpand-1 '(->> 5 (- 3) (* 2)))
[(-> 5 (- 3) (* 2)) (->> 5 (- 3) (* 2))]
:::
>>>
`macroexpand-1` mostra o que o compilador recebe: a seta some, e sobram chamadas comuns. Não há custo quando o programa roda. E o lugar importa: um deu 4, o outro deu -4.

## Outras setas
:::ways
Só se a condição valer | `cond->` pula os passos que não se aplicam. | close-order | (close-order {:total 1000, :coupon 200})
Parar no `nil` | `some->` não chama o próximo passo se o valor faltar. Episódio 18. | - | (some-> {:a {:b 1}} :a :b inc)
Escolher o lugar | `as->` dá um nome ao valor que passa. | - | (as-> [1 2 3] items (map inc items) (vec items) (conj items 0))
:::

## Criar uma função ligando outras
<<<
`comp` junta funções. A da direita roda primeiro, como na matemática.
:::code clean
:::
---
:::run
(clean "  Hello ")
((comp inc #(* 2 %)) 5)
((juxt min max) 3 9 4)
:::
>>>
`juxt` chama várias funções com os mesmos argumentos e junta as respostas num vetor. Use seta quando você já tem o valor, e `comp` quando quer uma função para usar depois.

## Transducer: o passo sem a coleção
Cada `map` ou `filter` da seta cria uma sequência no meio do caminho. Chamados *sem a coleção*, eles viram receitas, e `comp` junta tudo numa caminhada só.
:::scene 290 Duas caminhadas viram uma
text a 240 25 passo a passo
tag v 50 75 dados :dark
tag m 175 75 map :dark
tag s 292 75 meio :red
tag f 420 75 filter :dark
arrow x 90,75 146,75
arrow y 204,75 256,75
arrow z 328,75 372,75
text b 240 160 com transducer
tag v2 70 215 dados :dark
tag one 290 215 map + filter :blue
arrow w 110,215 206,215
step Com a seta | Entre um passo e outro nasce uma sequência que só existe para o próximo passo consumir.
step Com transducer | Cada item atravessa todos os passos antes do próximo começar. Nada no meio.
  s :ghost
  one :green
:::
<<<
:::code small-even-triples
:::
Com transducer, leia o `comp` *de cima para baixo*: o item passa primeiro pelo `map`.
---
:::run
(into [] small-even-triples (range))
(sequence small-even-triples [1 2 3 4])
(transduce small-even-triples + 0 (range))
:::
>>>
A mesma receita serviu para montar um vetor, uma sequência e uma soma. E funcionou com uma origem sem fim, porque `take` avisa quando basta.
:::read
Medido | Três passos e uma soma em um milhão de números: 19 ms com sequências, 8 ms com transducer.
Quando usar | Coleção grande, ou receita usada em vários lugares. No resto, a seta é mais fácil de ler.
:::
Medida feita com Clojure 1.12.6 e Java 25 num i5-12400F.
