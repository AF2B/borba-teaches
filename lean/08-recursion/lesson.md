# Toda recursão precisa ter fim
topic: Recursão e término
> Em Haskell, uma função pode rodar para sempre. Em Lean, você mostra que ela termina. Não é capricho: uma função sem fim permitiria provar qualquer coisa.

:::scene 280 `total [5, 3, 2]` encolhe a cada passo
tag a 130 40 [5, 3, 2] :dark
tag -b 130 100 [3, 2] :dark
tag -c 130 160 [2] :dark
tag -d 130 220 [] :green
text n 350 40 tamanho 3
text -n2 350 100 tamanho 2
text -n3 350 160 tamanho 1
text -n4 350 220 tamanho 0
step Começa com três itens | A chamada recursiva recebe só o resto da lista.
step O resto é menor | Tirar um item sempre diminui. Lean percebe isso pelo padrão `first :: rest`.
  show b n2
  . show c n3
step Um natural não diminui para sempre | Chega a zero, no caso base. Logo, a função termina, para *qualquer* lista.
  show d n4
:::
<<<
:::code total;countdown
:::
---
:::run
#eval total [5, 3, 2]
#eval countdown 3
:::
Quando a chamada recebe um pedaço do próprio argumento, a recursão é *estrutural* e Lean aceita sem pedir nada.
>>>

## O que acontece se não diminui
:::run
!def forever (n : Nat) : Nat := forever (n + 1)
:::
Imagine que fosse aceito: uma função `f n = f n + 1` daria um número igual a ele mais um. Disso se prova `0 = 1`, e de `0 = 1` se prova tudo. A exigência de término protege as provas.

## Quando Lean não vê sozinho
O maior divisor comum chama com `a % b`. Diminui, mas é preciso dizer *o quê* diminui e *por quê*.
:::scene 240 `gcd 48 36`
tag a 90 50 48
tag b 200 50 36 :blue
tag -a2 90 110 36
tag -b2 200 110 12 :blue
tag -a3 90 170 12
tag -b3 200 170 0 :blue
text t 370 50 b = 36
text -t2 370 110 48 % 36 = 12
text -t3 370 170 36 % 12 = 0
step A medida é o `b` | `termination_by b` aponta o que olhar.
step O resto é menor que o divisor | `Nat.mod_lt` é um teorema da biblioteca que diz exatamente isso, quando `b` não é zero.
  show a2 b2
  . show t2
step Chegou a zero | A resposta é 12.
  show a3 b3
  . show t3
:::
<<<
:::code gcd
:::
---
:::run
#eval gcd 48 36
#check @Nat.mod_lt
:::
O `h` do `if h : b = 0` guarda a informação de que `b` não é zero. O `have` usa essa informação para deixar anotado o que Lean precisa saber. Em casos simples, Lean acha esse argumento sem ajuda.
>>>

## Três saídas
:::ways
Estrutural | Chame com um pedaço do argumento. A melhor opção, também para provar. | total
Com medida | `termination_by` diz o que diminui. | gcd | #eval gcd 48 36
`partial` | Desiste de mostrar o fim. Roda, mas nada se prova sobre ela. | collatz | #eval collatz 27
:::
A função `collatz` é um problema em aberto: ninguém sabe provar que ela termina para todo número.

## E a memória?
Lean é estrito, então não existe a promessa acumulada do Haskell. Mas a conta à espera na pilha existe. Com a chamada em última posição, vira um laço:
<<<
:::code fastTotal
:::
---
:::run
#eval fastTotal (List.range 1001)
:::
`where` define a função auxiliar `go`, com o acumulador.
>>>
