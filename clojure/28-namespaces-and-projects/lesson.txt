# Dividir o programa em arquivos
topic: Namespaces e projeto
> Um namespace é um arquivo com nome. Ele diz do que precisa, o que oferece e o que é só dele. E um arquivo `deps.edn` transforma uma pasta em projeto.

:::scene 280 `shop.price` por dentro e por fora
frame module 10 50 285 200 shop.price
tag parse 215 90 parse :green
tag render 215 150 render :green
tag form 95 110 price-form :ghost
tag units 95 190 cents-... :ghost
cube main 400 145 episode28
arrow a 258,90 338,125
arrow b 265,150 338,150
text -no 395 40 não enxerga :red
step As funções públicas saem | Quem importa vê `parse` e `render`.
step O resto fica dentro | `price-form` é detalhe, marcado com `^:private`. Pode mudar amanhã sem quebrar ninguém.
  form :dark
  . units :dark
step De fora, o que é privado não existe | Tentar usar é erro na compilação.
  form :red
  . show no
:::
:::file shop/src/shop/price.clj
:::
O nome segue a pasta: `shop.price` mora em `shop/price.clj`. Hífen no nome vira sublinhado no arquivo: `price-list` mora em `price_list.clj`.

## Usar o outro arquivo
<<<
:::code total
:::
---
:::run
(price/parse "12.50")
(price/parse "12.5")
(total ["12.50" "3.05" "free"])
!(str price/price-form)
:::
>>>
:::read
(:require [shop.price :as price]) | Carrega o arquivo e dá um apelido a ele.
price/parse | O nome do apelido, uma barra, a função. Quem lê sabe de onde veio.
:refer [parse] | Traz o nome sem apelido. Deixe para casos como os testes.
(:import (java.time LocalDate)) | Para classes do Java, não para arquivos do Clojure.
:::
Para rodar este episódio, salve também o `shop/price.clj` dentro de `src`.

## O projeto: `deps.edn`
Ele diz onde está o código, de que bibliotecas ele depende e quais são os modos de rodar.
:::scene 270 O que o `deps.edn` liga
tag edn 240 50 deps.edn :blue
tag src 80 140 src :dark
tag test 240 140 test :dark
tag lib 390 140 bibliotecas :dark
arrow a 190,68 100,120
arrow b 240,68 240,120
arrow c 290,68 370,120
text t 240 225 classpath
step `:paths` | As pastas onde o Clojure procura os arquivos.
  src :green
step `:deps` | Bibliotecas com nome e versão exata. A ferramenta baixa e guarda no seu computador.
  lib :green
step `:aliases` | Modos com nome. O `:test` acrescenta a pasta de testes e as bibliotecas de teste, só quando você pede.
  test :green
step Tudo vira uma lista de lugares | O *classpath*. Quando algo “não foi encontrado”, é nessa lista que falta.
  t :green
:::
<<<
:::file shop/deps.edn
:::
---
:::file shop/test/shop/price_test.clj
:::
>>>
:::read
clj | Abre o REPL com o projeto carregado.
clojure -M -m shop.main | Roda a função `-main` daquele namespace.
clojure -M:test | Roda com o modo `:test`, que aqui executa os testes.
clojure -Stree | Mostra as bibliotecas e de onde cada uma veio.
:::

## Como dividir
<<<
### Por assunto
Um arquivo por ideia do problema: `price`, `order`, `report`. Não um arquivo “funções” e outro “constantes”.
---
### Numa direção só
Se `order` usa `price`, então `price` não usa `order`. O Clojure recusa dois arquivos que dependem um do outro.
>>>
### Recarregar sem fechar
Mudou o arquivo? No REPL, `(require 'shop.price :reload)` carrega de novo. O editor faz isso por você com um atalho, e é assim que se programa em Clojure: com o programa vivo ao lado.
