# O mundo fica na borda
topic: Arquivos e efeitos
> Ler um arquivo, imprimir, olhar o relógio: tudo isso depende do mundo de fora e pode mudar a cada vez. Deixe essas coisas numa camada fina, e o miolo do programa continua puro e fácil de testar.

:::scene 270 Borda e núcleo
frame edge 15 45 450 195 borda: efeitos
frame core 150 85 180 110 núcleo puro
tag file 75 140 ler :dark
tag total 240 140 total :dark
tag out 405 140 mostrar :dark
arrow a 106,140 196,140
arrow b 284,140 346,140
step A borda lê | `total-of-file` abre o arquivo. Pode falhar: o arquivo pode não existir.
  file :blue
step O núcleo calcula | `total` recebe linhas e devolve um número. Não sabe de onde vieram.
  file :dark
  total :blue
step A borda mostra | Só no fim alguém imprime. Para testar o cálculo, basta um vetor com três textos.
  total :dark
  out :blue
:::
<<<
:::code parse-order;total
:::
---
:::run
(parse-order "ana, 1250")
(total ["ana, 1250" "bia, 300"])
:::
>>>
Nenhum arquivo foi aberto até aqui.

## Ler um arquivo
<<<
:::file orders.txt
:::
---
:::code total-of-file
:::
:::run
(total-of-file (io/resource "orders.txt"))
(slurp (io/resource "orders.txt"))
:::
>>>
:::read
slurp | O arquivo inteiro num texto. Bom para arquivo pequeno.
line-seq | Uma linha por vez. Serve para arquivo de qualquer tamanho.
with-open | Fecha o arquivo no fim, mesmo se der erro no meio.
io/resource | Procura o arquivo junto do código. Para um caminho qualquer, passe o texto: `"data/orders.txt"`.
:::
Para rodar este episódio, salve também o `orders.txt`, na mesma pasta do código.

## Uma armadilha: preguiça e arquivo fechado
:::scene 270 O arquivo fecha cedo demais
frame open 30 50 240 170 with-open
tag file 100 100 arquivo :blue
tag seq 190 170 promessa :dark
tag user 400 170 quem usa :dark
arrow a 253,170 337,170
text -boom 400 220 fechado! :red
step `map` devolve uma promessa | Nenhuma linha foi lida ainda.
step O `with-open` termina | E fecha o arquivo, como prometeu.
  file :ghost
  open :ghost
step Alguém pede a primeira linha | Tarde demais.
  user :red
  . show boom
:::
<<<
:::code lines-too-late
:::
---
:::run
!(vec (lines-too-late (io/resource "orders.txt")))
:::
>>>
Dentro do `with-open`, termine a conta: use `mapv`, `reduce`, `transduce` ou `into`. Não devolva uma sequência preguiçosa.

## Gravar dados e ler de volta
O formato de dados do Clojure se chama *EDN*. É a própria escrita da linguagem: mapas, vetores, keywords.
<<<
:::code save!;load-data
:::
---
:::run
(def path (str (java.io.File/createTempFile "orders" ".edn")))
(save! path {:customer "Ana", :items [1 2]})
(slurp path)
(load-data path)
(io/delete-file path)
:::
>>>
Para dado de fora, use sempre `clojure.edn/read-string`. O `read-string` do núcleo pode *executar código* escrito dentro do texto.

## Fazer algo com cada item
:::ways
Chamar uma função | Devolve `nil`. | - | (run! println ["tea" "coffee"])
Com corpo maior | A mesma escrita do `for`. | - | (doseq [item ["tea" "coffee"]] (println "-" item))
Uma quantidade de vezes | O contador começa em zero. | - | (dotimes [n 2] (println n))
Várias ações em ordem | Vale a última. | - | (do (println "saving") :done)
Capturar o que foi impresso | Útil em teste. | - | (with-out-str (print "hi"))
:::

## O começo de um programa
:::read
-main | A função que `clojure -M -m nome` chama. Os argumentos da linha de comando chegam como textos.
(read-line) | Espera a pessoa digitar uma linha.
(System/getenv "HOME") | Uma variável de ambiente. Segredos ficam nelas, nunca no código.
:::
Receba o que vem de fora por parâmetro: a hora, o caminho, a configuração. Uma função que recebe a hora pode ser testada com qualquer hora.
