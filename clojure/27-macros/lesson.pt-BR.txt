# O código também é um dado
topic: Macros
> `(+ 1 2)` é uma lista com três itens. Se código é lista, um programa pode montar e transformar código com as funções que você já conhece. Uma macro faz isso antes de o programa rodar.

:::scene 260 Três tempos
cube read 90 108 ler
cube expand 240 108 expandir
cube eval 390 108 executar
arrow a 148,108 182,108
arrow b 298,108 332,108
tag v 110 225 "(unless x y)" :dark
step Ler | O texto vira dados: listas, símbolos, números. Ainda não há programa.
  read :blue
step Expandir | Se o primeiro item é uma macro, ela recebe os *dados* e devolve outros dados.
  read :white
  expand :blue
  v @ 240 225
  . v = (if x nil (do y)) :dark
step Executar | O compilador só vê o resultado. A macro já não existe.
  expand :white
  eval :blue
  v @ 360 225
  . v = resposta :green
:::

## Código em pedaços
O apóstrofo diz “não execute, me dê o dado”.
:::run
(first '(+ 1 2))
(count '(+ 1 (* 2 3)))
(eval (list '+ 1 2))
(map type '(+ 1 "a" :b))
:::
<<<
Como é dado, dá para escrever uma função que simplifica contas, sem macro nenhuma:
:::code simplify
:::
---
:::run
(simplify '(+ 0 (+ 3 0) 4))
(simplify '(+ x 0))
:::
>>>
Na segunda, `x` é só um símbolo: ninguém perguntou quanto ele vale. Por isso a função compara com `(= 0 %)`, que aceita qualquer coisa. `zero?` só aceita número e falharia aqui.

## Por que uma função não basta
`unless` deve rodar o corpo só quando o teste falha. Uma função recebe os valores *já calculados*:
<<<
:::code unless-function
:::
:::run
!(unless-function true (/ 1 0))
:::
---
:::code unless
:::
:::run
(unless true (/ 1 0))
(unless false :ran)
:::
>>>
A função tentou dividir por zero antes de olhar o teste. A macro recebeu o *código* `(/ 1 0)` e decidiu onde colocá-lo.

## Ler uma macro
Uma macro é um molde de código com buracos.
:::read
` | A crase abre o molde. Tudo dentro é copiado como está.
~condition | Um buraco: aqui entra o código que veio em `condition`.
~@body | Um buraco para vários: a lista é aberta, sem os parênteses.
value# | Um nome novo a cada uso, para não bater com um nome seu.
:::
:::run
(macroexpand-1 '(unless ready (println "wait") :later))
:::
`macroexpand-1` mostra o código que a macro devolveu. É a primeira ferramenta quando uma macro se comporta mal.

## Um exemplo que só macro faz
<<<
:::code timed
:::
---
:::run
(timed "sum" (+ 1 2))
:::
>>>
O resultado inclui o *próprio código* que foi executado. Uma função nunca saberia que o 3 veio de `(+ 1 2)`. É assim que os testes do episódio 29 mostram a conta que falhou.

## Você já usa macros
:::run
(macroexpand-1 '(when ready :go))
(macroexpand-1 '(defn one [] 1))
(macroexpand-1 '(-> 5 inc str))
:::
`when`, `cond`, `defn`, `->`, `and`, `or`, `for`: quase toda a linguagem é feita de macros sobre poucas formas básicas.

## Quando escrever uma
:::scene 200 Da mais simples à mais cara
tag a 80 90 dados :green
tag b 240 90 funções :blue
tag c 400 90 macros :red
arrow x 124,90 184,90
arrow y 296,90 346,90
text t 240 160 pare no primeiro que resolver
step Dados resolvem? | Um mapa de configuração é mais fácil de ler, testar e mudar.
step Uma função resolve? | Ela pode ser passada adiante e composta. Uma macro não pode.
step Só então uma macro | Quando precisa controlar *se* ou *quando* algo roda, ou precisa do código em si.
:::
