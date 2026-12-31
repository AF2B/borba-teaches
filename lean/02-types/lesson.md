# Tudo tem tipo, até o tipo
topic: Tipos
> Em Lean, valores têm tipo, tipos têm tipo, e afirmações matemáticas também são tipos. Entender essa escada agora deixa as provas naturais depois.

:::scene 290 A escada dos tipos
tag a 110 250 5
tag b 110 175 Nat :dark
tag c 110 100 Type :dark
tag d 110 30 Type 1 :dark
tag -p 340 250 uma prova :blue
tag -q 340 175 2 + 2 = 4 :blue
tag -r 340 100 Prop :blue
arrow x 110,230 110,195
arrow y 110,155 110,120
arrow z 110,80 110,50
arrow -u 340,230 340,195
arrow -v 340,155 340,120
arrow -w 304,100 148,100
step O 5 é um `Nat` | Todo valor pertence a um tipo.
step `Nat` é um `Type` | O próprio tipo é um valor que se pode usar, e o tipo dele é `Type`.
  c :green
step `Type` é um `Type 1` | A escada segue para cima. Se `Type` contivesse a si mesmo, daria para provar um absurdo.
  c :dark
  d :green
step Do outro lado, as afirmações | `2 + 2 = 4` é um tipo, do andar `Prop`, que também é um `Type`. Uma prova é um valor desse tipo. Episódio 17.
  d :dark
  show q r v
  . show p u w
:::
:::run
#check 5
#check Nat
#check Type
#check 2 + 2 = 4
#check Prop
:::

## Os tipos do dia a dia
:::ways
`Nat` | Natural, sem limite. O tipo padrão de um número. | stars | #eval stars
`Int` | Inteiro com sinal, sem limite. | balance
`Bool` | `true` ou `false`, com letra minúscula. | isPaid
`Char` | Um caractere. | grade
`String` | Um texto. | city
`Float` | Aproximado, 64 bits. Quase não aparece em provas. | weight
:::

## O encaixe é conferido
:::scene 230 `isLarge "oi"`
pipe in 0,108 185,108
pipe out 295,108 480,108
cube machine 240 106 n > 100 | isLarge
tag -number 0 0 250
tag -answer 0 0 true :blue
tag -word 80 50 "oi" :red
text -no 95 165 não é Nat :red
step Um `Nat` entra | A função pede `Nat`, recebe `Nat`.
  number >> in
step Um `Bool` sai | O tipo prometido depois dos dois pontos.
  answer >> out
step Um texto não | O erro aparece no editor, ao lado da linha.
  show word
  . show no
:::
:::run
#eval isLarge 250
!#eval isLarge "oi"
:::

## Lean deduz, você confirma
Dá para omitir muitos tipos. Um número sem tipo vira `Nat`. `(x : T)` diz qual você quer.
:::run
#check fun n => n + 1
#check (5 : Int)
#check isLarge
#check @id
:::
Escreva o tipo dos parâmetros e da resposta em toda definição. Nas provas, o tipo *é* o enunciado.

## Não há conversão escondida que perca informação
De `Nat` para `Int` Lean converte sozinho, porque todo natural é inteiro. A seta `↑` mostra onde. O caminho de volta você pede, e decide o que fazer com o negativo:
:::run
#check fun (n : Nat) (i : Int) => n + i
#eval (-5 : Int).toNat
#eval (-5 : Int).natAbs
:::
