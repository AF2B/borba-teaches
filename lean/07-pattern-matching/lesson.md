# Desenhe a forma e pegue as partes
topic: Casamento de padrões
> Igual ao Haskell, com uma diferença importante: em Lean, esquecer um caso não compila. E essa mesma escrita vai servir para provar por casos.

:::scene 260 `previous 5`
tag v 100 50 5
text p1 100 130 0
text p2 100 200 n + 1
tag -r1 330 130 0 :ghost
tag -r2 330 200 n = 4 :blue
arrow a 130,130 300,130
arrow b 146,200 280,200
step O 5 chega | Um natural é zero ou é o seguinte de alguém.
step É zero? | Não. Segue para a próxima linha.
  show r1
  . p1 :red
step É `n + 1`? | Sim, com `n` igual a 4. O padrão fez a conta ao contrário.
  p2 :green
  . show r2
:::
<<<
:::code previous;summary
:::
---
:::run
#eval previous 5
#eval previous 0
#eval summary ["ana", "bia", "caio"]
#eval summary []
:::
>>>
Quando a função começa direto com `|`, cada linha é um caso e o parâmetro não precisa de nome.

## As formas que você pode desenhar
:::read
0, 'a', "yes" | Um valor exato.
n + 1 | Um natural que não é zero. `n` é o anterior.
[] , first :: rest | Lista vazia, ou com pelo menos um item.
(a, b) | Um par.
.negSucc n | Um construtor pelo nome curto. O ponto diz “deste tipo”.
_ | Qualquer valor, sem nome.
:::
:::ways
Dois valores juntos | Separe por vírgula. | sameSign | #eval sameSign (-2) 7
Com `let` | Quando só existe uma forma possível. | lineTotal | #eval lineTotal (300, 4)
Uma pergunta só | `matches` devolve `Bool`. | - | #eval [1, 2] matches _ :: _
:::

Lean não tem as guardas do Haskell. Para juntar forma e condição, use `if` dentro do caso:
:::run
#eval match 7 with
  | 0 => "zero"
  | n => if n > 5 then "big" else "small"
:::

## O compilador cobra todos os casos
:::run
!def bad : List Nat → Nat
  | first :: _ => first
!def unused : Nat → String
  | _ => "any"
  | 0 => "zero"
:::
No primeiro, falta a lista vazia. No segundo, a última linha nunca seria alcançada.

## Por baixo dos panos: todo tipo traz o seu “por casos”
:::scene 230 A regra que nasce com o tipo
frame nat 20 55 170 120 Nat
tag z 105 90 zero :dark
tag s 105 140 succ n :dark
cube rec 350 115 | casesOn
arrow a 152,90 285,100
arrow b 158,140 285,130
step Dois construtores | Só há duas formas de fazer um natural.
step Uma regra para usar | Para responder sobre qualquer natural, basta responder para `zero` e para `succ n`. Lean cria essa regra com o tipo.
  rec :blue
step `match` vira essa regra | Por isso faltar um caso é erro: a regra pede uma resposta para cada construtor. Na segunda metade da série, a mesma regra faz provas.
  z :green
  s :green
:::
:::run
#check @Nat.casesOn
:::
Não precisa decorar essa assinatura. Repare só que ela pede uma parte para `zero` e uma para `n + 1`.
