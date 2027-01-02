# O valor não muda, a referência sim
topic: Estado com atom
> Um estoque muda com o tempo. Em Clojure, o mapa do estoque continua imutável. O que muda é um *atom*: uma referência que aponta para o valor de agora.

:::scene 270 `(swap! stock take-one :coffee)`
cube atom 90 120 stock | atom
tag v1 330 60 {:coffee 2} :blue
tag -v2 330 180 {:coffee 1} :blue
arrow a 150,100 250,68
arrow -b 150,140 250,172
text t 330 240 take-one
step O atom aponta para um valor | O mapa em si nunca é alterado.
step `swap!` chama a sua função | Ela recebe o valor atual e devolve o próximo. É uma função pura.
  show v2
step A referência passa a apontar para o novo | De uma vez só. Ninguém vê o meio do caminho.
  hide a
  . show b
  v1 :ghost
step Quem tinha o valor antigo continua com ele | Uma leitura feita antes segue válida: é uma foto daquele instante.
  v1 :dark
:::
<<<
:::code new-stock;take-one;sell!
:::
---
:::run
(def stock (new-stock {:coffee 2, :tea 5}))
@stock
(sell! stock :coffee)
@stock
(deref stock)
:::
>>>
:::read
(atom valor) | Cria a referência.
@stock | Lê o valor de agora. O mesmo que `(deref stock)`.
(swap! a f x) | Troca por `(f atual x)`. Devolve o novo valor.
(reset! a valor) | Troca sem olhar o atual.
:::
O `!` no nome avisa: esta função muda algo.

## A regra que o atom defende
O `:validator` é conferido antes de cada troca. Se recusar, nada muda.
:::run
(sell! stock :coffee)
!(sell! stock :coffee)
@stock
:::
O estoque nunca fica negativo, nem por um instante.

## Muitas threads ao mesmo tempo
<<<
:::code count-in-parallel
:::
---
:::run
(count-in-parallel 8 10000)
:::
Oito threads, dez mil somas cada uma. Nenhuma se perdeu, e ninguém usou trava.
>>>
:::scene 290 Duas threads chegam juntas
cube atom 240 90 5 | atom
tag a 80 60 thread A :dark
tag b 400 60 thread B :dark
text ta 80 110 leu 5
text tb 400 110 leu 5
text na 80 160 calculou 6
text nb 400 160 calculou 6
text t 240 255 quem troca primeiro?
step As duas leem 5 | E as duas calculam 6.
step A troca primeiro | O atom ainda valia 5, como ela leu. A troca vale.
  a :green
  atom = 6 :blue
  t = ainda era 5? sim
step B tenta trocar | O atom não vale mais 5. A troca é recusada.
  atom :white
  b :red
  t = ainda era 5? não
step B refaz a conta | Lê 6, calcula 7 e tenta de novo. Agora vale.
  tb = leu 6
  nb = calculou 7
  b :green
  . atom = 7 :blue
  t = ninguém esperou
:::
O nome é *compare and set*: troque só se ainda for o que eu li. É uma instrução do próprio processador.

## A consequência: a função pode rodar mais de uma vez
Por isso, dentro do `swap!` só entra função pura. Nada de imprimir, gravar arquivo ou chamar um serviço.
<<<
### Errado
Ler e trocar em dois passos. Entre um e outro, outra thread pode entrar, e uma mudança some.
:::read
(reset! counter (inc @counter)) | Duas operações separadas.
:::
---
### Certo
Entregar a função, e deixar o atom cuidar do resto.
:::read
(swap! counter inc) | Uma operação só.
:::
>>>

## Observar mudanças
:::run
(add-watch stock :log (fn [_ _ old new] (println (:tea old) "->" (:tea new))))
(sell! stock :tea)
(remove-watch stock :log)
:::

## Quanto estado um programa precisa?
Menos do que parece. O caminho comum: funções puras no centro, e um ou dois atoms na borda, criados na partida e passados como parâmetro. Um atom global que qualquer função altera traz de volta os problemas que a imutabilidade resolveu.
