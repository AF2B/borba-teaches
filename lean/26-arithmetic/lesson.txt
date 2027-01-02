# Deixe a conta com a máquina
topic: Aritmética automática
> Boa parte das provas sobre programas é conta chata: isto cabe naquilo, a soma fecha. A tática `omega` resolve essas sozinha, com regras claras sobre o que ela sabe.

:::scene 250 Dividir 100 em três, sem perder nada
tag all 240 45 100 :blue
tag -a 90 150 33 :dark
tag -b 240 150 33 :dark
tag -c 390 150 34 :green
arrow -x 212,65 116,130
arrow -y 240,65 240,130
arrow -z 268,65 364,130
text n 240 215 100 / 3 = 33, resto 1
step 100 não se divide por 3 | Três partes de 33 dão 99. Sumiria uma unidade.
step As duas primeiras são iguais | 33 cada uma.
  show x y
  . show a b
step A última fica com o que falta | Por subtração, e não por outra divisão. Assim o total fecha sempre.
  show z
  . show c
  . n = 33 + 33 + 34 = 100 :green
:::
<<<
:::code splitInThree
:::
---
:::code split_conserves;split_is_fair
:::
:::run
#eval splitInThree 100
:::
>>>
`simp only` abre a definição, e `omega` fecha. Vale para qualquer valor, não só para 100.

## O que `omega` entende
:::read
+, -, * por número fixo | Em `Nat` e em `Int`. Conhece a subtração que para no zero.
/ e % por número fixo | `n / 3`, `n % 2`.
=, ≠, <, ≤ | E combinações com `∧`, `∨`, `¬`, `→`.
Os fatos à vista | Usa sozinho as hipóteses do contexto.
:::
:::run
example (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
example (a b : Nat) (h : b ≤ a) : a - b + b = a := by omega
example (n : Nat) (h : n % 2 = 1) : (n + 1) % 2 = 0 := by omega
example (a b : Int) (h : 2 * a + 3 * b = 7) (k : a = 2) : b = 1 := by omega
:::

## O que ele não entende
:::run
!example (a b : Nat) : a * b = b * a := by omega
example (a b : Nat) : a * b = b * a := Nat.mul_comm a b
!example (a b : Nat) : a - b + b = a := by omega
:::
Letra vezes letra não é linear, e fica de fora. No último caso ele tem razão em recusar: se `b` for maior que `a`, a afirmação é falsa. A mensagem lista as condições de um possível contraexemplo.
:::scene 230 `a - b + b` nem sempre volta
tag a 80 60 3 :blue
tag b 200 60 - 5 :dark
tag -c 320 60 0 :red
tag -d 420 60 5 :red
arrow x 106,60 162,60
arrow -y 238,60 296,60
arrow -z 342,60 396,60
text n 240 160 3 - 5
step Tira 5 de 3 | Em `Nat`, para no zero. A informação se perdeu.
  show y
  . show c
step Soma 5 de volta | Dá 5, e não 3.
  n = 3 - 5 + 5 = 5
  show z
  . show d
step Por isso a hipótese | Com `b ≤ a`, a subtração não trunca, e a volta é exata.
  n = precisa de b ≤ a :green
:::

## As ferramentas automáticas
:::ways
`decide` | Caso fechado, sem letras. Testa e pronto. | - | example : 2 ^ 10 = 1024 := by decide
`omega` | Contas lineares com inteiros e naturais. | - | example (x : Nat) (h : x > 3) : x ≠ 2 := by omega
`simp` | Reescrever com as regras da biblioteca. | - | example (a : Nat) : a * 1 + 0 = a := by simp
`grind` | Junta fatos, igualdades e casos. Mais forte e mais lento. | - | example (f : Nat → Nat) (a b : Nat) (h : a = b) (k : f a = 3) : f b = 3 := by grind
:::
Para números de tamanho fixo existe ainda `bv_decide`, que raciocina bit a bit. Ela pede `import Std.Tactic.BVDecide` no começo do arquivo.

## Tamanho fixo é outra matemática
<<<
:::run
example (n : Nat) : n + 1 > n := by omega
example : ¬ ∀ n : UInt8, n + 1 > n := by
  intro all
  exact absurd (all 255) (by decide)
:::
---
Em `Nat`, o seguinte é sempre maior. Em `UInt8`, 255 mais 1 dá 0. O mesmo enunciado é verdadeiro num tipo e falso no outro.
>>>
Quando provar algo com `Nat` sobre um programa que roda com `Int` de 64 bits em outra linguagem, essa diferença fica de fora da prova. O episódio 29 trata disso.
