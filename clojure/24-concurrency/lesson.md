# Várias coisas ao mesmo tempo
topic: Concorrência
> Como os dados não mudam, dividi-los entre threads é seguro. Falta escolher a ferramenta: esperar um resultado, mudar duas coisas juntas, ou deixar o trabalho para depois.

:::scene 280 Três perguntas de 100 ms
text a 80 40 um por vez
tag s1 130 85 100 :dark
tag s2 220 85 100 :dark
tag s3 310 85 100 :dark
text ts 420 85 300 ms
text b 100 145 com future
tag p1 130 180 100 :blue
tag p2 130 218 100 :blue
tag p3 130 256 100 :blue
text -tp 420 218 100 ms :green
step Uma de cada vez | Cada pergunta espera a anterior terminar.
step Cada uma numa thread | `future` começa o trabalho e devolve na hora uma promessa de resultado.
step `deref` espera | Quando você pede o valor com `@`, ele espera se ainda não chegou. O total é o da mais lenta.
  show tp
:::
<<<
:::code slow-price;total-in-parallel
:::
---
:::run
(total-in-parallel [:coffee :bread :tea])
(def answer (future (+ 1 2)))
@answer
(realized? answer)
:::
>>>
Repare no `mapv`. Com `map`, as futures só nasceriam quando alguém pedisse os valores, e talvez uma por uma.

## Nunca espere para sempre
Toda espera por algo de fora precisa de um prazo.
<<<
:::code price-or-timeout
:::
---
:::run
(price-or-timeout :coffee 2000)
(price-or-timeout :coffee 10)
:::
>>>
Passado o prazo, você recebe o valor combinado, `:timeout`, e decide o que fazer.

## Mudar duas coisas juntas
Um `atom` cuida de um valor. Para dois que precisam andar juntos, use `ref` e uma transação.
:::scene 260 Tudo ou nada
frame tx 130 40 220 180 dosync
tag one 240 90 conta A: 100 :dark
tag two 240 160 conta B: 50 :dark
text t 240 240 total: 150
step Duas contas | O total tem de ser sempre o mesmo.
step A transação começa | As mudanças ficam só dentro dela. Quem olha de fora vê os valores antigos.
  tx :blue
  one = conta A: 70
step As duas valem de uma vez | Se outra transação mexeu nas mesmas contas antes, esta recomeça com os valores novos.
  two = conta B: 80
  . tx :green
  t = total: 150 :green
step Se algo falhar no meio | Uma exceção desfaz tudo. Nunca existe dinheiro que saiu de uma e não chegou na outra.
  one = conta A: 100
  two = conta B: 50
  tx :red
:::
<<<
:::code transfer!
:::
---
:::run
(def one (ref 100))
(def other (ref 50))
(transfer! one other 30)
[@one @other]
!(transfer! one other 500)
[@one @other]
:::
>>>
Nenhum centavo some, mesmo com milhares de transferências cruzadas:
<<<
:::code busy-transfers
:::
---
:::run
(busy-transfers 10000)
:::
>>>
Como no `swap!`, o corpo de `dosync` pode rodar mais de uma vez. Só dados dentro dele, nenhum efeito.

## As outras peças
:::ways
Entregar um valor depois | `promise` é uma caixa vazia. Quem lê espera alguém entregar. | - | (let [box (promise)] (deliver box 42) @box)
Calcular só se pedirem, uma vez | `delay` guarda o resultado. | - | (let [config (delay (println "loading") :ready)] [@config @config])
Fila de mudanças | `agent` aplica uma por vez, em outra thread. | - | (let [log (agent [])] (send log conj :a) (await log) @log)
`map` em paralelo | Só compensa quando cada item custa caro. | - | (pmap slow-price [:coffee :tea])
:::

## Qual usar
:::read
atom | Um valor compartilhado. É a escolha em quase todos os casos.
future | Fazer algo agora em outra thread e pegar o resultado depois.
ref | Dois ou mais valores que mudam juntos. Raro: em geral, um atom com um mapa resolve.
agent | Mudanças em ordem, sem esperar por elas.
core.async | Filas e canais. É uma biblioteca à parte, fora deste episódio.
:::
No fim do arquivo há um `shutdown-agents`. Sem ele, as threads das futures seguram o programa aberto por cerca de um minuto depois do fim.
