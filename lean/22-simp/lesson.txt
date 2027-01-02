# Simplificar até sobrar o óbvio
topic: simp
> `simp` aplica muitas regras prontas, da esquerda para a direita, até nada mais mudar. Você pode ensinar as suas. É a tática que mais economiza trabalho.

:::scene 270 `three_items`
tag g 240 60 empty.add.add.add.count
text rule 240 140 quero: 3
text n 240 220 regras: @[simp]
step O objetivo tem uma expressão grande | Três adições num carrinho vazio, e a contagem.
step `count_add` se aplica | Cada adição sai de dentro e vira `+ 1`.
  g = empty.add.add.count + 1 :blue
step De novo, e de novo | A regra é usada quantas vezes for possível.
  g = empty.count + 1 + 1 + 1
step `count_empty` e a conta | O vazio conta 0. Sobra `3 = 3`, que fecha sozinho.
  g = 0 + 1 + 1 + 1
  . g = 3 :green
:::
<<<
:::code Cart;Cart.add;Cart.count
:::
---
:::code Cart.count_empty;Cart.count_add
:::
:::code three_items
:::
>>>
:::read
@[simp] | “Use esta regra sempre que puder.” Vai antes do teorema.
simp | Usa as regras marcadas, as suas e as da biblioteca.
simp [Cart.add] | Usa também esta definição, só desta vez.
simp only [a, b] | Usa *só* estas.
simp at h | Simplifica o fato `h`.
:::

## Boa regra e má regra
Uma regra de `simp` deve deixar a expressão mais *simples*. O lado direito precisa ser menor, ou mais direto, que o esquerdo.
:::scene 240 Para onde a regra leva
tag a 110 80 a + b :dark
tag b 360 80 b + a :dark
arrow go 168,70 312,70
arrow back 312,95 168,95
text n 240 190 vai e volta sem fim :red
step Trocar a ordem não simplifica | `a + b = b + a` se aplica ao próprio resultado. Lean percebe esse caso e limita, mas a regra não ajuda.
step Contar menos simplifica | O tamanho de um carrinho com mais um item vira o tamanho do carrinho, mais um. Sempre chega ao fim.
  a = add ... :blue
  b = + 1 :green
  hide back
  . n = sempre diminui :green
:::

## O que `simp` usou?
:::run
example (values : List Nat) : (values ++ []).length + 0 = values.length := by
  simp?
!example (a b : Nat) : a = b := by
  simp
:::
`simp?` mostra a lista de regras usadas, pronta para copiar.

## Por que trocar por `simp only`
No fim de uma prova, `simp` solto é seguro: ou fecha ou falha. No *meio*, é frágil. Uma versão nova da biblioteca traz regras novas, o objetivo intermediário muda, e a linha seguinte quebra.
:::ways
`simp` | Fecha o objetivo de uma vez. | - | example (xs : List Nat) : ([] ++ xs).length = xs.length := by simp
`simp only` | No meio da prova. Você controla cada regra. | - | example (a b : Nat) (h : a = b) : a + 0 = b := by simp only [Nat.add_zero]; exact h
`simp [h]` | Usa um fato seu como regra. | - | example (a : Nat) (h : a = 3) : a + 1 = 4 := by simp [h]
`simp_all` | Simplifica fatos e objetivo, uns com os outros. | - | example (a b : Nat) (h : a = 2) (k : b = a) : b = 2 := by simp_all
:::

## Quando `simp` não basta
Ele só reescreve. Não faz indução, não escolhe o número de um “existe”, não resolve desigualdades com várias letras. Quando para no meio, olhe o que sobrou: muitas vezes é o fato que falta provar antes, com nome próprio.
