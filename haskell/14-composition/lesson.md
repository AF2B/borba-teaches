# Ligar uma função na outra
topic: Composição
> Programas grandes são funções pequenas ligadas pelo cano. O ponto `.` faz a ligação, e o resultado é outra função.

:::scene 230 `length . filter long . words`
pipe one 0,100 55,100
pipe two 125,100 185,100
pipe three 295,100 355,100
pipe out 425,100 480,100
cube w 85 98 | words
cube f 240 98 | filter
cube l 395 98 | length
tag -text 0 0 texto
tag -all 0 0 4
tag -long 0 0 2
tag -n 0 0 2 :blue
step Entra um texto | `"strong black coffee now"` chega na função da *direita*: `words`.
  text >> one
step Quatro palavras seguem | `words` separou o texto. A saída dela é a entrada da próxima.
  all >> two
step Só as longas passam | Ficam `strong`, `black` e `coffee`: três palavras com mais de 4 letras.
  long = 3
  long >> three
step Sai o total | `length` conta. O conjunto todo é uma função de `String` para `Int`.
  n = 3
  n >> out
:::
<<<
:::code countLongWords
:::
---
:::run
countLongWords "strong black coffee now"
(length . words) "one two"
:type length . words
:::
>>>
`(f . g) x` é o mesmo que `f (g x)`. A saída de `g` precisa ter o tipo da entrada de `f`, senão não compila.

## O cifrão economiza parênteses
`$` só aplica a função, mas com a menor prioridade de todas. Tudo à direita vira um argumento só.
:::run
sum (map (* 2) (filter even [1 .. 6]))
sum $ map (* 2) $ filter even [1 .. 6]
map ($ 10) [(+ 1), (* 2)]
:::

## Três jeitos de escrever a mesma ligação
:::ways
Ponto | A função nova não cita o parâmetro. Lê da direita para a esquerda. | countLongWords
Cano (`&`) | Lê de cima para baixo, na ordem em que acontece. Vem de `Data.Function`. | countLongWords'
Nome no meio | Um `where` com nome bom explica mais do que uma linha longa. | isPalindrome | isPalindrome "Never odd or even"
:::

## Quando não esconder o parâmetro
Tirar o parâmetro (estilo *point-free*) ajuda quando a linha vira uma sequência clara de passos. Se for preciso parar para decifrar, escreva o parâmetro.
:::run
let clear price quantity = price * quantity
let puzzle = (. (*)) . (.)
clear 300 4
:type puzzle
:::
A segunda compila, mas ninguém lê.

## Por baixo dos panos
`f . g` cria uma função que guarda `f` e `g`. Com `-O`, o GHC costuma copiar as duas para dentro e apagar a ligação. Em lista, ele também funde passos vizinhos: `map f . map g` vira uma caminhada só. O nome é *fusion*.
:::scene 210 Duas caminhadas viram uma
tag l1 60 60 lista :dark
tag m1 190 60 map g :blue
tag m2 320 60 map f :blue
tag o1 430 60 lista :dark
arrow a 100,60 143,60
arrow b 236,60 273,60
arrow c 366,60 388,60
tag -l2 60 150 lista :dark
tag -m 250 150 map (f . g) :blue
tag -o2 430 150 lista :dark
arrow -d 100,150 173,150
arrow -e 328,150 388,150
step Como você escreveu | Dois `map`. Lido ao pé da letra, haveria uma lista no meio.
step Como o GHC pode compilar | Uma caminhada, sem a lista do meio. Você escreve claro e o compilador junta.
  show l2 m o2 d e
:::
