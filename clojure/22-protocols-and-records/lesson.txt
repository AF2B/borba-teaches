# Um contrato que vários tipos cumprem
topic: Protocolos e records
> Um protocolo é uma lista de funções que um tipo promete ter. Quem usa só conhece o contrato. Quem cumpre pode ser um tipo seu, um texto do Java e até `nil`.

:::scene 280 `display` escolhe pelo tipo
tag v 70 120 Money 1250 :blue
cube f 240 118 display
text a 400 50 Money
text b 400 120 String
text c 400 190 nil
arrow in 148,120 180,120
arrow x 298,95 364,60
arrow y 298,120 360,120
arrow z 298,145 378,180
text r 240 250 qual corpo roda?
step Um nome, vários corpos | `display` existe para cada tipo que cumpre o contrato.
step Com `Money` | Roda o corpo de `Money`.
  a :green
  r = "12.50"
step Com um texto | Outro tipo, outro corpo. Quem escolhe é o tipo do primeiro argumento.
  v = "coffee"
  a :white
  b :green
  r = "coffee"
step Com `nil` | Também pode ter um corpo. Some uma fonte comum de erro.
  v = nil
  b :white
  c :green
  r = "-"
:::
<<<
:::code Display;Money
:::
---
:::code (extend-protocol Display
:::
>>>
:::run
(display (->Money 1250))
(display "coffee")
(display nil)
!(display 42)
:::
A mensagem da última é direta: ninguém disse como mostrar um `Long`.

## Record: um mapa com tipo
`defrecord` cria um tipo com campos fixos. Ele continua se comportando como mapa.
<<<
:::run
(def coffee (->Money 1250))
(:cents coffee)
(assoc coffee :cents 300)
(map->Money {:cents 990})
(= coffee (->Money 1250))
(= coffee {:cents 1250})
:::
---
:::read
(->Money 1250) | Cria pela ordem dos campos.
(map->Money {...}) | Cria a partir de um mapa.
(instance? Money x) | Pergunta se é desse tipo.
:::
Um record não é igual a um mapa com os mesmos campos: o tipo também conta.
>>>

## Programar para o contrato
<<<
`cell` não sabe que tipos existem. Só usa as duas funções do contrato.
:::code cell
:::
---
:::run
(cell 8 "tea")
(cell 8 (->Money 1250))
(cell 8 nil)
:::
>>>
Repare no que aconteceu com `String`: é uma classe do Java, escrita décadas atrás, e agora cumpre um contrato que você inventou hoje. Ninguém precisou alterar nem herdar.

## As formas de cumprir
:::ways
Dentro do `defrecord` | O tipo é seu e nasce cumprindo. | Money
`extend-protocol` | O tipo já existe, seu ou não. | - | (width "coffee")
`reify` | Um objeto de uso único, sem nome de tipo. | loud | (display (loud "sale"))
:::

## Por baixo dos panos: uma interface do Java
:::scene 230 Dois caminhos até o corpo
cube call 90 108 display
tag fast 340 60 dentro do record :green
tag slow 340 160 extend-protocol :dark
arrow x 148,95 216,66
arrow y 148,125 230,152
step `defprotocol` cria uma interface do Java | E uma função do Clojure com o mesmo nome.
step Record que cumpre por dentro | A classe implementa a interface. A chamada é um método comum da JVM, o caminho mais rápido.
  call :blue
step Tipo estendido de fora | A função consulta uma tabela por classe e guarda a última resposta. Um pouco mais lento, e quase nunca faz diferença.
  slow :blue
:::

## Comece por mapas
:::read
Mapa | O padrão para dados. Aberto, fácil de ver e de mudar.
Record | Muitos objetos com os mesmos campos, ou um tipo que cumpre protocolos.
Protocolo | Várias funções juntas, com corpos diferentes por tipo: um banco de dados real e um de teste, por exemplo.
:::
Não crie um record para cada entidade do sistema por hábito. Um mapa e boas funções resolvem a maioria dos casos.
