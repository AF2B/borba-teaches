# Texto não muda, nasce outro
topic: Texto
> O texto do Clojure é o `String` do Java. Nenhuma função altera um texto: todas devolvem um novo. As ferramentas ficam em `clojure.string`.

:::scene 250 `(slug "  Strong Coffee ")`
tag a 240 40 "  Strong Coffee " :dark
tag -b 240 95 "Strong Coffee" :dark
tag -c 240 150 "strong coffee" :dark
tag -d 240 205 "strong-coffee" :blue
step O texto chega com sobras | Espaços nas pontas, maiúsculas, espaço no meio.
step `trim` corta as pontas | Nasce um texto novo. O original continua igual.
  show b
step `lower-case` troca as letras | Mais um texto novo.
  show c
step `replace` troca os espaços | `\s+` quer dizer “um ou mais espaços”. O resultado serve de endereço.
  show d
:::
<<<
:::code slug
:::
---
:::run
(slug "  Strong Black Coffee ")
(str/upper-case "abc")
(str/split "a,b,c" #",")
(str/includes? "black coffee" "cof")
:::
>>>
O `->` passa o resultado de uma linha para a próxima. Ele tem um episódio só dele, o 16.

## Trazer as ferramentas
O começo do arquivo diz de onde vêm as funções e que apelido usar:
:::read
(:require [clojure.string :as str]) | Dentro do `ns`. Daqui em diante, `str/trim` é o `trim` de lá.
(str "a" 1) | Junta tudo num texto. É outra coisa: uma função do núcleo, sem barra.
:::

## Montar um texto
:::ways
Juntar valores | `str` aceita qualquer tipo, e `nil` vira nada. | - | (str "total: " 12 nil "!")
Juntar com separador | Uma linha de CSV, por exemplo. | csv-line | (csv-line ["ana" 1250])
Com molde | `%d` é inteiro, `%02d` completa com zero, `%s` é texto. | price-label | (price-label 1205)
Um pedaço | Do começo ao fim, sem incluir o fim. | - | (subs "coffee" 0 3)
Letra por letra | O texto vira uma sequência de caracteres. | - | (seq "abc")
De volta | `apply` entrega cada letra como argumento. | - | (apply str (reverse "abc"))
:::

## Procurar com expressão regular
Uma expressão regular é um molde de texto. Em Clojure, ela vai entre `#"` e `"`.
<<<
:::code order-code?
:::
---
:::run
(order-code? "AB1234")
(order-code? "AB12345")
(re-find #"\d+" "order 42, box 7")
(re-seq #"\d+" "order 42, box 7")
:::
>>>
:::read
re-matches | O texto *inteiro* precisa caber no molde. É a certa para conferir entrada.
re-find | O primeiro pedaço que cabe, em qualquer lugar.
re-seq | Todos os pedaços.
:::

## Por baixo dos panos: o custo de juntar num laço
Como o texto não muda, juntar dois copia os dois.
:::scene 280 Juntar mil pedaços
tag a 110 60 a :dark
tag b 110 110 ab :dark
tag c 110 160 abc :dark
tag d 110 210 abcd :dark
text ta 110 255 copia tudo de novo
frame box 300 90 130 90 join
tag e 365 135 abcd :blue
text tb 365 255 copia uma vez
step Com `str` a cada passo | Cada texto novo copia tudo o que já havia. O trabalho cresce com o quadrado do tamanho.
step Com `str/join` | As peças vão para um espaço que cresce, e o texto final é montado uma vez.
  box :white
  . e :green
step A diferença, medida | 20 mil números juntos: 191 ms com `str` num laço, 0,4 ms com `str/join`.
  ta = 191 ms :red
  tb = 0,4 ms :green
:::
Medida feita com Clojure 1.12.6 e Java 25 num i5-12400F. O número muda de máquina para máquina. A diferença de tamanho, não.

## `print` ou `pr`
<<<
:::run
(println "café" \a :paid)
(prn "café" \a :paid)
(pr-str {:city "Recife"})
:::
---
:::read
println | Para pessoas: sem aspas.
prn | Para programas: com aspas, do jeito que o Clojure lê de volta.
pr-str | O mesmo que `pr`, mas devolve o texto.
:::
>>>
O `nil` no fim é o valor que `println` devolve. O texto impresso é um efeito, não a resposta.
