# Variável é nome, não caixa
topic: Nomes e funções
> Em Haskell, `=` não guarda um valor num lugar. Ele diz o que um nome significa, e isso não muda mais.

<<<
:::scene 230 Em muitas linguagens: uma caixa
caption: O conteúdo troca. Para saber quanto vale `price`, você precisa saber *quando* olhou.
pipe in 0,60 150,60 150,112 275,112
cube box 330 110 | price
tag -old 440 50 10 :ghost
tag -ten 0 0 10
tag -twelve 0 0 12
step
  ten >> in
  . box = 10
step
  twelve >> in
  . box = 12
  . show old
step
:::
---
:::scene 230 Em Haskell: um nome
caption: O nome fica ligado ao 10. Definir `price` de novo no mesmo arquivo não compila.
tag name 75 62 price :dark
pipe link 120,62 225,62 225,102 320,102
pipe in 0,186 205,186
cube value 375 100 10
tag -flow 0 0 = :blue
tag -other 0 0 12 :red
text -no 360 200 não compila :red
step
  flow >> link
step
  other > in
  . show no
step
  flow >> link
:::
>>>
Como na matemática: se *x* é 10, ele é 10 na página inteira. Você pode trocar o nome pelo valor em qualquer lugar e o programa continua igual.
No GHCi, o terminal interativo, repetir o `let` é aceito. Ele cria *outro* nome `price`, por cima do antigo. Quem já usava o antigo continua vendo 10:
:::run
let price = 10 :: Int
let total = price + 2
let price = 99 :: Int
price
total
:::

## Função é máquina: entra valor, sai valor
A mesma entrada dá sempre a mesma saída. A máquina não guarda nada de uma chamada para outra nem mexe em nada fora dela.
<<<
:::scene 240 Um valor entra
caption: Chamar é substituir: `double 5` vira `5 * 2`, que vira `10`.
pipe in 0,58 110,58 110,104 190,104
pipe out 290,104 370,104 370,58 480,58
cube machine 240 102 n * 2 | double
tag -input 0 0 5
tag -output 0 0 10 :blue
step
  input >> in
  . machine = 5 * 2
step
  machine = n * 2
  output >> out
step
  input = 8
  input >> in
  . machine = 8 * 2
step
  machine = n * 2
  output = 16
  output >> out
:::
---
:::scene 240 Dois valores entram, um por vez
caption: `add 3` já é uma função pronta, esperando o segundo número.
pipe a 110,0 110,75
pipe -b 320,0 320,75
pipe link 160,132 270,132
pipe -out 370,132 480,132
cube add 110 130 add | recebe 3
cube -new 320 130 add 3 | recebe 4
tag -three 0 0 3
tag -four 0 0 4
tag -made 0 0 add 3 :blue
tag -seven 0 0 7 :blue
step
  three >> a
  . made >> link
step
  show new b out
  four >> b
  . seven >> out
step
:::
>>>
:::read
double :: Int -> Int | O tipo: `double` recebe um inteiro e devolve um inteiro. Leia `::` como “tem o tipo”.
double n = n * 2 | A definição: `double` de `n` é `n` vezes 2. Não precisa de `return`: o corpo já é o resultado.
double 5 | A chamada: nome, espaço, valor. Sem parênteses nem vírgula.
add :: Int -> Int -> Int | Lê-se `Int -> (Int -> Int)`: recebe um inteiro e devolve uma função.
:::

## Por baixo dos panos: Haskell só calcula quando alguém pede
Ao definir `total = price + 2`, nenhuma soma acontece. Fica na memória uma promessa de conta, chamada *thunk*. Clique num passo para ir até ele.
:::scene 310 A promessa e o valor
pipe ask 84,126 84,52 350,52 350,82
pipe answer 350,202 350,262 84,262 84,158
cube memory 350 142 price + 2 :dark
tag asker 84 142 total :dark
text label 205 120 somas
text count 205 152 0
tag -question 0 0 ? :blue
tag -reply 0 0 12
step Você define | A memória guarda a conta por fazer e o caminho até `price`.
step Alguém pede | `print total` precisa do número. Só agora a conta roda.
  question >> ask
  . memory = 10 + 2 :blue
step A promessa vira valor | O 12 toma o lugar da conta e volta para quem pediu.
  memory = 12 :white
  count = 1
  reply >> answer
step Pedem de novo | O 12 já está lá. Nenhuma conta nova.
  question >> ask
  . reply >> answer
:::
<<<
## Veja no GHCi
`:sprint` mostra o que já foi calculado, sem forçar a conta. O `_` é a promessa.
:::run
let shipping = 2 :: Int
let bill = shipping + 10
:sprint bill
print bill
:sprint bill
:::
---
## E a função, onde fica?
`double` vira um trecho de código de máquina, gravado no programa. Chamar é ir até ele levando o argumento.
Já `add 3` ocupa um lugar na memória, porque precisa lembrar do 3.
Com otimização ligada (`-O`), se o GHC prova que o valor vai ser usado, ele calcula direto, sem criar a promessa. Também pode copiar o corpo da função para o lugar da chamada. O resultado é o mesmo.
>>>

## Cinco formas de dar nome a um valor
:::ways
No topo do arquivo | O arquivo inteiro enxerga o nome. | price
Com `where` | O resultado vem primeiro, o detalhe depois. | total
Com `let ... in` | O detalhe vem primeiro, o resultado depois. | totalWithLet
Desmontando um valor | Um par vira dois nomes de uma vez. | smallest
Como parâmetro | `n` nasce a cada chamada e só existe dentro da função. | double
:::
Existe mais uma, `<-`, usada com ações como ler o teclado. Ela aparece no episódio 26.

## Sete formas de criar uma função
:::ways
Equação | A forma do dia a dia: nome, parâmetro, corpo. | double | double 5
Um caso por linha | O Haskell usa a primeira linha que combina com a entrada. | describe | describe 3
Com condições (guardas) | Vale a primeira condição verdadeira, de cima para baixo. | size | size 42
Sem nome (lambda) | Para usar uma vez, ali mesmo. Aqui, `map` aplica a função a cada item da lista. | - | map (\n -> n * 2 + 1) [1, 2, 3]
Preenchendo só uma parte | Dê menos valores do que ela pede e ganhe outra função. | addThree | addThree 4
Juntando duas | O ponto liga as máquinas. A da direita roda primeiro. | addThenDouble | addThenDouble 4
Operador próprio | Função com símbolo no lugar do nome, usada no meio. | (|+|) | (-3) |+| 4
:::
