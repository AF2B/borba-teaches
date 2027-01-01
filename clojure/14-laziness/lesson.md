# Só o que alguém pediu é calculado
topic: Preguiça
> `map` não percorre nada quando você chama. Ele devolve uma promessa de sequência, e cada pedaço só nasce quando alguém olha. Por isso uma sequência pode nem ter fim.

:::scene 230 `(take 3 powers)`
tag a 60 90 ? :ghost
tag b 160 90 ? :ghost
tag c 260 90 ? :ghost
tag d 360 90 ... :ghost
arrow x 80,90 138,90
arrow y 180,90 238,90
arrow z 280,90 328,90
text who 240 180 ninguém pediu ainda
step A sequência sem fim é uma promessa | `powers` sabe produzir o próximo valor. Ainda não produziu.
step Alguém pede o primeiro | Uma peça é calculada. A próxima continua como promessa.
  who = pediram 1
  . a = 1 :blue
step Pedem mais dois | Cada valor nasce do anterior, na hora.
  who = pediram 3
  b = 2 :blue
  . c = 4 :blue
step E para | O resto nunca é calculado.
  who = o resto não existe
:::
<<<
:::code powers;first-above
:::
---
:::run
(take 8 powers)
(first-above 1000)
:::
>>>
Não digite só `powers` no REPL: ele tentaria mostrar todos, para sempre.

## Ver acontecer
`noisy-inc` imprime cada vez que roda. Assim dá para saber *quando*.
<<<
:::code noisy-inc
:::
---
:::run
(def later (map noisy-inc [1 2 3]))
(first later)
(second later)
:::
>>>
A definição não imprimiu nada. O primeiro pedido imprimiu os *três*, e o segundo nenhum. Por quê?
:::scene 250 Trabalho em blocos
frame block 30 50 300 90 bloco de até 32
tag a 80 100 2 :ghost
tag b 180 100 3 :ghost
tag c 280 100 4 :ghost
tag more 410 100 resto :ghost
text t 240 200 pediram o primeiro
step Pedir um calcula o bloco | Quando a origem é um vetor ou um `range`, o Clojure calcula até 32 itens de uma vez, para andar mais rápido.
  a :blue
  . b :blue
  . c :blue
step O resultado fica guardado | O segundo pedido acha o valor pronto. A conta não se repete.
  t = pediram o segundo
  b :green
step O próximo bloco espera | Só é calculado se alguém chegar até ele.
  t = ninguém chegou lá
:::
Conclusão prática: não conte com “calcula exatamente um por vez”. Conte com “pode calcular menos do que tudo”.

## Criar as suas
:::ways
Repetir uma função | Cada valor vem do anterior. | - | (take 5 (iterate inc 10))
Números | Sem argumento, `range` não tem fim. | - | (take 3 (range))
Girar uma coleção | Recomeça quando acaba. | - | (take 5 (cycle [:a :b]))
Repetir um valor | Com ou sem quantidade. | - | (repeat 3 :x)
Com `lazy-seq` | O corpo só roda quando alguém pede. A recursão não estoura a pilha. | fibonacci | (take 10 (fibonacci 0 1))
:::

## O que a preguiça cobra
### Efeito dentro de `map` pode não acontecer
Se ninguém olhar o resultado, nada roda. Para *fazer* algo com cada item, use `run!` ou `doseq`.
<<<
:::run
(do (map println [1 2]) :done)
:::
---
:::run
(do (run! println [1 2]) :done)
:::
>>>
### O erro aparece longe
A falha só acontece quando alguém usa o valor.
:::run
(def broken (map #(/ 10 %) [1 0]))
!(vec broken)
:::
### Segurar o começo segura tudo
Se um nome aponta para o início de uma sequência enorme, ela fica inteira na memória, mesmo depois de percorrida. Em função, passe a sequência adiante em vez de dar nome e guardar.

## Quando tirar a preguiça
:::read
mapv, filterv | Fazem tudo agora e devolvem vetor.
(into [] ...) | Junta tudo agora.
(doall itens) | Calcula tudo e devolve a sequência.
(run! f itens) | Só pelo efeito. Devolve `nil`.
:::
Regra prática: preguiça no meio da conta, vetor na resposta que você entrega ou guarda.
