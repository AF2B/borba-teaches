# Uma linguagem para programar e provar
topic: Nomes e funções
> Em Lean você escreve programas e também demonstrações sobre eles, no mesmo arquivo. A primeira metade da série é programar. A segunda é provar. Tudo começa com `def`.

:::scene 230 Função é máquina, como em Clojure
pipe in 0,108 185,108
pipe out 295,108 480,108
cube machine 240 106 n * 2 | double
tag -input 0 0 5
tag -output 0 0 10 :blue
step Entra um número natural | `double 5` entrega o 5 para a função.
  input >> in
  . machine = 5 * 2
step Sai outro | A mesma entrada dá sempre a mesma saída. Nada fora da função muda.
  machine = n * 2
  output >> out
:::
<<<
:::code price;double;add
:::
---
:::run
#eval price
#eval double 5
#eval add 3 4
#check double
:::
>>>
:::read
def double | Dá nome a uma definição.
(n : Nat) | O parâmetro e o tipo dele. `Nat` é número natural: 0, 1, 2...
: Nat | O tipo da resposta.
:= n * 2 | A definição. Em Lean é `:=`, porque o `=` fica reservado para *afirmar* igualdade.
#eval | Calcula e mostra. É um comando para você, não faz parte do programa.
#check | Mostra o tipo.
:::

## O que muda em relação a Clojure
:::read
O tipo vem junto do parâmetro | `(n : Nat)`. Em Clojure, o tipo só aparece quando o programa roda.
Ordem importa | Só dá para usar o que já foi definido acima.
Os parênteses agrupam | A chamada é `double 5`. Em Clojure, `(double 5)`.
Toda função precisa terminar | É a garantia que permite provar coisas. Episódio 08.
:::
:::scene 220 Estrito: primeiro o argumento
tag call 130 60 double (2 + 3) :dark
tag -step 130 150 double 5 :blue
tag -done 370 150 10 :green
arrow -a 130,80 130,130
arrow -b 200,150 342,150
text note 370 60 nada calculado
step A chamada tem uma conta dentro | Lean é *estrito*, como Clojure: resolve de dentro para fora.
step Lean calcula o argumento | A soma acontece antes de a função começar.
  show a step
  . note = soma pronta
step E só então chama | Não há promessa guardada na memória. O custo aparece onde você escreveu.
  show b
  . show done
:::

## Formas de criar
:::ways
Valor com nome | O tipo depois dos dois pontos. | price
Nome local | `let` vale só dentro da definição. | total | #eval total
Função | Parâmetros entre parênteses. | add
Função sem nome | O `fn` do Clojure se chama `fun`. | - | #eval (fun n => n * 2 + 1) 5
Um ponto no lugar do parâmetro | `·` marca onde o argumento entra. | - | #eval [1, 2, 3].map (· * 2)
Só uma parte dos argumentos | Sobra uma função, à espera do resto. | addThree | #eval addThree 4
Juntar duas | O `∘` é o `comp` do Clojure. Digite `\comp`. | addThenDouble | #eval addThenDouble 4
:::
Símbolos como `→` se digitam no editor com barra e nome: `\to`, `\comp`, `\forall`.

## Por baixo dos panos: três leitores
:::scene 250 Do texto à garantia
tag text 55 110 def ... :dark
cube elab 175 110 | elaborador
cube kernel 305 110 | núcleo
tag -ok 425 45 aceito :green
tag -c 418 175 código C :blue
arrow a 108,110 118,110
arrow b 232,110 248,110
arrow -d 362,95 400,66
arrow -e 362,130 400,155
step O elaborador completa | Descobre tipos que você não escreveu e monta o termo completo.
  text :blue
step O núcleo confere | Um programa pequeno verifica cada termo. É nele que se confia, também nas provas.
  show d
  . show ok
step O compilador gera código | Para rodar de verdade, a definição vira C e depois um executável.
  show e
  . show c
:::
Definir o mesmo nome duas vezes é erro. Em Clojure, a segunda definição tomaria o lugar da primeira:
:::run
!def price : Nat := 12
:::
