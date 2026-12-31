# Uma função para todos os tipos
topic: Polimorfismo
> `reverse` funciona com lista de números, de textos, de qualquer coisa. Ela não olha os itens, então não precisa saber o tipo deles.

:::scene 230 `swap :: (a, b) -> (b, a)`
frame in 20 60 170 100 entra
frame out 290 60 170 100 sai
tag x 65 110 1 :blue
tag y 135 110 "um"
arrow go 194,110 286,110
tag -x2 415 110 1 :blue
tag -y2 340 110 "um"
text types 240 200 a = Int, b = String
step Um número e um texto | `a` e `b` são variáveis de tipo. Aqui `a` virou `Int` e `b` virou `String`.
step A função só troca de lugar | Ela não soma, não compara, não imprime. Só move.
  show y2
  . show x2
step Com outros tipos, o mesmo código | Agora `a` é `Bool` e `b` é `Char`. Nada foi reescrito.
  x = True
  y = 'z'
  x2 = True
  y2 = 'z'
  types = a = Bool, b = Char
:::
:::run
swap (1, "um")
swap (True, 'z')
reverse [3, 1, 2]
reverse "abc"
:type reverse
:::
Letra minúscula no tipo quer dizer “qualquer tipo, escolha de quem chama”. A mesma letra é sempre o mesmo tipo dentro daquela assinatura.

## O tipo conta o que a função *não* pode fazer
Se a função não sabe o que é `a`, ela não consegue inventar um `a` nem mudar um. Isso reduz muito o que ela pode ser.
:::read
a -> a | Só pode devolver o que recebeu.
(a, b) -> a | Só pode devolver a primeira parte.
[a] -> [a] | Pode reordenar, repetir ou descartar. Nunca criar um item novo.
[a] -> Int | Só depende do tamanho, nunca do conteúdo.
:::
Essa propriedade se chama *parametricidade*. Ela vale para funções que terminam e não falham. Por isso um tipo mais geral é também um tipo mais seguro.

## Tipos com parâmetro
<<<
:::code Box;mapBox
:::
---
:::run
open (Box "price" 1250)
mapBox length (Box "name" "coffee")
:type Box "name"
:type mapBox
:::
>>>
`Box` sozinho não é o tipo de um valor: falta dizer de quê. `Box Int` e `Box String` são. Lista funciona igual, com escrita própria: `[Int]`.

## Quando “qualquer tipo” é demais
:::run
!let { biggest :: a -> a -> a; biggest one other = if one > other then one else other }
:type max
:::
Comparar exige saber comparar. `Ord a =>` diz: qualquer tipo, *desde que* tenha ordem. São as classes de tipos, no episódio 22.

## Por baixo dos panos: uma cópia só
:::scene 220 Todo valor cabe no mesmo lugar
cube code 240 105 swap | um código só
tag a 70 60 Int :dark
tag b 70 150 String :dark
tag c 410 60 Bool :dark
tag d 410 150 Char :dark
arrow one 98,60 180,85
arrow two 118,150 180,130
arrow three 378,60 300,85
arrow four 378,150 300,130
step Um endereço por valor | A função recebe endereços, todos do mesmo tamanho, não importa o tipo do outro lado.
step Por isso basta um código | `swap` é compilada uma vez e serve para todos.
  code :blue
:::
O preço é seguir o endereço para achar o valor. Quando compensa, o GHC cria uma versão especial para um tipo, com o número direto. Isso se chama *especialização*.
