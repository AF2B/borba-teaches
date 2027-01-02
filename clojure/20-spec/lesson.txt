# Confira na entrada, confie depois
topic: Spec
> Sem tipos declarados, quem garante que o dado de fora tem a forma certa? Você descreve a forma com `clojure.spec` e confere uma vez, na porta. Daí para dentro, o código confia.

:::scene 260 A porta do programa
pipe in 0,110 180,110
frame inside 330 50 130 130 dentro
cube gate 240 108 ::order | valid?
pipe out 300,110 395,110
tag -good 0 0 pedido
tag -bad 0 0 pedido :red
text -why 240 235 {:paths [...]} :red
step Chega um dado de fora | De um arquivo, de uma tela, de outro sistema. Pode ter qualquer coisa.
step Está na forma certa? | Passa. Ninguém lá dentro confere de novo.
  good >> in
  . good > out
  . gate :green
step Não está | Não entra. A resposta diz onde está o problema.
  gate :red
  bad >> in
  . show why
:::

## Uma descrição é uma pergunta com nome
Qualquer função que responde sim ou não serve. `s/def` guarda a descrição com uma keyword.
<<<
:::code ::id;::customer;::percent;::status
:::
---
:::run
(s/valid? ::id 7)
(s/valid? ::id -7)
(s/valid? ::customer "  ")
(s/valid? ::percent 130)
(s/valid? ::status :paid)
:::
>>>
:::read
::id | Dois-pontos em dobro: a keyword ganha o nome deste arquivo como sobrenome.
s/and | Precisa passar em todas.
#{:open :paid} | Um conjunto é a lista fechada de opções.
s/int-in 0 101 | De 0 a 100. O fim não entra.
:::

## Mapas e coleções
<<<
:::code ::order;::item;::items
:::
---
:::read
s/keys | O mapa tem estas chaves, e cada valor segue a descrição de mesmo nome.
:req-un | Obrigatórias. O `un` quer dizer que no mapa a chave não tem sobrenome.
:opt-un | Podem faltar. Se vierem, são conferidas.
s/coll-of | Uma coleção em que todo item segue a descrição.
:::
>>>
:::run
(s/valid? ::order good-order)
(s/valid? ::order bad-order)
(s/valid? ::order (assoc good-order :note "extra"))
:::
Chave a mais é aceita de propósito. Assim, um sistema pode mandar um campo novo sem quebrar o outro.

## O que está errado, exatamente
:::run
(s/explain ::order bad-order)
(accept-order bad-order)
:::
Leia `in: [:items 0 :cents]` como um endereço: dentro de `:items`, no primeiro item, o campo `:cents`. Serve direto em `get-in`.
:::code accept-order
:::
A porta devolve um mapa de erro, como no episódio anterior. O texto do `explain` é para quem programa. Para o cliente, escreva a sua frase. E cuidado: ele inclui o valor recebido, então não mande para o log um dado pessoal.

## Duas formas possíveis
<<<
:::code ::contact
:::
---
:::run
(s/conform ::contact 5550100)
(s/conform ::contact "ana@example.com")
(s/conform ::contact "ana")
:::
>>>
`conform` diz *qual* das formas serviu. Quando nenhuma serve, devolve `:clojure.spec.alpha/invalid`.

## Onde conferir
:::scene 210 Só nas bordas
frame core 130 50 220 110 núcleo
tag file 60 105 csv :dark
tag http 425 105 http :dark
tag a 190 105 f :dark
tag b 290 105 g :dark
arrow x 90,105 166,105
arrow y 388,105 314,105
text t 240 190 conferir onde entra
step Cada entrada tem uma porta | Arquivo, requisição, resposta de outro serviço.
  file :blue
  http :blue
step Entre funções suas, não | Conferir tudo em todo lugar deixa o programa lento e cheio de ruído.
  core :green
  t = dentro, confiar
:::
Spec confere quando o programa roda, não quando compila. Um erro num caminho que ninguém testou continua escondido. Por isso o episódio 29 trata de testes.
