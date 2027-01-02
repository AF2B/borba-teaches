# Lista para provar, array para rodar
topic: Pares, listas e arrays
> A lista tem a forma mais simples possível, ótima para demonstrar. O array é um bloco de memória, ótimo para o processador. Lean tem os dois, e você escolhe pelo uso.

:::scene 280 Dois jeitos de guardar três números
text t1 70 30 List
tag a 70 80 10
tag b 190 80 3
tag c 310 80 0
tag e 420 80 [] :ghost
arrow x 94,80 166,80
arrow y 212,80 286,80
arrow z 332,80 396,80
text t2 70 160 Array
frame block 60 185 220 60
tag p 100 215 10 :blue
tag q 170 215 3 :blue
tag r 240 215 0 :blue
text note 385 215 lado a lado
step Lista: uma célula aponta para a outra | Pôr na frente é barato. Chegar ao terceiro exige passar pelos dois primeiros.
step Array: um bloco só | Qualquer posição se acha com uma conta. O processador lê os vizinhos de uma vez.
  note = acesso direto
:::
:::read
("coffee", 1250) | Um par, do tipo `String × Nat`. Digite `\x` para o `×`.
item.1, item.2 | As duas partes. Também `item.fst` e `item.snd`.
[1250, 300, 990] | Uma lista: `List Nat`.
#[10, 3, 0] | Um array: `Array Nat`.
500 :: prices | Põe na frente. Em Lean o cons tem dois pares de pontos, porque `:` é do tipo.
:::
:::run
#eval item.1
#eval withDelivery prices
#eval prices ++ [100]
#eval prices.length
#eval stock.push 7
#eval stock.size
:::
O ponto depois de um valor chama uma função do tipo dele: `prices.length` é `List.length prices`.

## Acessar uma posição sem susto
Pegar o item 9 de uma lista de 3 não faz sentido. Lean pede que você diga o que fazer.
:::ways
`xs[i]` | Exige prova de que `i` cabe. Com números fixos, Lean acha sozinho. | - | #eval stock[1]
`xs[i]?` | Devolve `Option`. Serve quando `i` vem de fora. | - | #eval stock[9]?
`xs.getD i v` | Um valor padrão se não couber. | - | #eval stock.getD 9 0
`xs[i]!` | Mostra um erro e usa um valor padrão. Só em teste. | - | #eval stock[1]!
:::
:::run
!#eval stock[9]
:::
A mensagem mostra a afirmação que Lean tentou provar: `9 < stock.size`. É sua primeira prova recusada.

## Por baixo dos panos: mudar no lugar, sem deixar de ser puro
Um valor nunca muda para quem está olhando. Mas se *ninguém mais* está olhando, Lean reaproveita a memória.
:::scene 270 `stock.set 1 9`
frame old 40 60 190 60
tag a 75 90 10
tag b 135 90 3
tag c 195 90 0
text refs 135 35 donos: 1
frame -new 40 180 190 60
tag -d 75 210 10 :blue
tag -e 135 210 9 :blue
tag -f 195 210 0 :blue
text what 365 90 um dono só
step Lean conta os donos | Cada objeto guarda quantos lugares apontam para ele.
step Um dono: escreve por cima | Ninguém mais veria o valor antigo. Não há cópia.
  b = 9 :green
  what = sem cópia
step Dois donos: copia antes | Alguém ainda usa o antigo. Lean cria outro bloco e muda o novo.
  b = 3 :white
  refs = donos: 2
  what = com cópia
  . show new d e f
:::
Isso dá a um programa puro a velocidade de um laço com escrita direta. Guardar uma cópia “por garantia” é justamente o que obriga a copiar.

## Operações comuns
:::run
#eval prices.map (· + 1)
#eval prices.filter (· < 1000)
#eval prices.foldl (· + ·) 0
#eval prices.reverse
#eval prices.zip ["a", "b", "c"]
#eval List.range 5
#eval stock.toList
#eval prices.contains 300
:::
