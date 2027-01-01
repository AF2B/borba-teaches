# Provar sobre listas de qualquer tamanho
topic: Indução em listas
> Uma lista é vazia, ou é um item na frente de outra lista. Os mesmos dois casos servem para provar. No fim deste episódio, a versão rápida de uma função é trocada pela simples, com garantia.

:::scene 260 `total (xs ++ ys)`
frame a 20 60 200 80 xs
tag x 70 105 5 :blue
tag rest 155 105 resto :dark
frame b 260 60 200 80 ys
tag y 360 105 ... :dark
text n 240 200 total de tudo
step Duas listas juntas | Queremos: o total das duas é a soma dos totais.
step Caso `nil` | Com `xs` vazia, sobra só `ys`. Zero mais o total dela.
  x :ghost
  rest :ghost
  n = 0 + total ys
step Caso `cons` | O 5 sai da soma. Para o resto, menor, o `ih` já garante.
  x :blue
  rest :green
  n = 5 + total resto + total ys :green
:::
<<<
:::code total;total_append
:::
---
:::run
example (xs ys : List Nat) : total (xs ++ ys) = total xs + total ys := by
  induction xs with
  | nil => simp [total]
  | cons first rest ih =>
    simp only [List.cons_append, total]
    trace_state
    rw [ih, Nat.add_assoc]
:::
>>>
É uma lei de *conservação*: dividir em partes e somar cada uma dá o mesmo total. Em Clojure, você testaria com duzentas listas sorteadas. Aqui vale para todas.

## Trocar a versão lenta pela rápida
A versão simples espera na pilha. A versão com acumulador é um laço. Fazem o mesmo?
<<<
:::code totalFrom
:::
---
:::code fast_is_right
:::
>>>
Tentar provar `totalFrom 0 values = total values` direto por indução trava: o `ih` fala do acumulador zero, e no passo seguinte ele já não é zero.
:::run
!example (values : List Nat) : totalFrom 0 values = total values := by
  induction values with
  | nil => rfl
  | cons first rest ih =>
    simp only [totalFrom, total]
    rw [ih]
:::
:::scene 260 Prove algo mais forte
tag weak 120 70 totalFrom 0 :red
text w2 120 120 só o zero
tag -strong 350 70 totalFrom sum :green
text -s2 350 120 qualquer começo
text n 240 210 ih não serve
step O enunciado fraco | Só fala do acumulador igual a zero. A segunda volta já começa com outro número.
step O enunciado forte | Para *qualquer* `sum`, o resultado é `sum` mais o total.
  show strong
  . show s2
  . n = ih serve em toda volta :green
step O fraco vira um caso | Com `sum` igual a zero, sai o que se queria.
  weak :green
:::
<<<
:::code totalFrom_eq
:::
---
:::read
generalizing sum | O `ih` passa a valer para todo `sum`, e não só para o atual.
simp [..., ih] | Abre as definições e usa a hipótese.
:::
>>>
Fortalecer o enunciado é o truque mais útil da indução. Ele aparece sempre que há um acumulador.

## O que a biblioteca já provou
Antes de provar algo sobre listas, procure. Quase sempre existe.
:::run
#check @List.length_append
#check @List.map_map
#check @List.reverse_reverse
example (xs : List Nat) : (xs.map (· + 1)).length = xs.length := by simp
example (f g : Nat → Nat) (xs : List Nat) : (xs.map f).map g = xs.map (g ∘ f) := by simp
:::
A última linha diz que dois `map` seguidos valem por um só, com as funções compostas. Em Clojure, é o que você espera do `map`. Aqui é um teorema.

## Os dois casos valem para qualquer tipo indutivo
:::ways
`Nat` | `zero` e `succ n ih`. | - | example (n : Nat) : n * 0 = 0 := by induction n <;> rfl
`List` | `nil` e `cons first rest ih`. | - | example (xs : List Nat) : xs ++ [] = xs := by induction xs <;> simp
`Bool` | Dois casos, sem `ih`: nenhum contém outro `Bool`. | - | example (b : Bool) : (!!b) = b := by cases b <;> rfl
:::
Com um tipo seu é igual: um caso por construtor, e um `ih` para cada parte que é do mesmo tipo. Na árvore de expressões do episódio 11, `add` traria dois.
