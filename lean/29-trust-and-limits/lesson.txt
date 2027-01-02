# Em que você confia quando Lean aceita
topic: Confiança e limites
> “Está provado” não quer dizer “o sistema não falha”. Quer dizer que *esta afirmação* segue *destes axiomas*. Este episódio mostra onde a garantia acaba.

:::scene 280 As camadas de uma garantia
tag spec 240 45 o enunciado :dark
tag proof 240 110 a prova :dark
tag kernel 240 175 o núcleo :dark
tag ax 240 240 os axiomas :dark
arrow a 240,65 240,90
arrow b 240,130 240,155
arrow c 240,195 240,220
step A prova não precisa de confiança | O núcleo confere cada passo. Não importa se foi escrita por você, por uma tática ou por uma IA.
  proof :green
step O núcleo, sim | É um programa pequeno, muito revisado, e há verificadores independentes. Pode ter defeito, mas é a parte menos provável.
  kernel :blue
step Os axiomas também | São poucos e conhecidos. Um axioma falso estraga tudo.
  ax :blue
step E o enunciado é com você | Ninguém confere se você escreveu o que queria dizer. É aqui que mais se erra.
  spec :red
:::

## O enunciado fraco
<<<
:::code Sorted;badSort;badSort_sorted
:::
---
:::run
#eval badSort [3, 1, 2]
#check badSort_sorted
:::
A função joga tudo fora. Uma lista vazia está em ordem, então o teorema é verdadeiro, e inútil.
>>>
O que faltou dizer: os *mesmos* elementos.
<<<
:::code SortsWell
:::
---
:::code badSort_is_bad
:::
>>>
Um hábito que ajuda: antes de provar, tente imaginar a pior função que cumpre o enunciado. Se ela for ruim, falta uma condição.

## `sorry`: a prova que falta
:::run
theorem later (n : Nat) : n < n + 1 := by
  sorry
#print axioms later
:::
`sorry` aceita qualquer coisa. Serve para rascunhar o caminho antes dos detalhes. Lean avisa, e `#print axioms` denuncia com `sorryAx`, mesmo que ele esteja escondido em outro teorema.

## Axiomas
:::run
theorem small : 2 < 3 := by decide
#print axioms small
#print axioms badSort_is_bad
#print axioms Classical.em
:::
:::read
propext | Afirmações equivalentes são iguais.
Quot.sound | Permite tratar como iguais coisas equivalentes. Dele sai que funções iguais em todo ponto são iguais.
Classical.choice | De “existe”, escolhe um. Dele sai “todo enunciado vale ou não vale”.
sorryAx | Prova incompleta. *Nunca* aceite num trabalho pronto.
:::
Os três primeiros são o padrão, usados em quase toda a matemática feita em Lean. Você também pode declarar um, e é por isso que se deve conferir:
<<<
:::run
axiom wrong : ∀ n : Nat, n < 5
theorem absurd_result : 1 = 2 := absurd (wrong 7) (by decide)
#print axioms absurd_result
:::
---
Um axioma falso prova qualquer coisa. Lean não reclama: só anota. No fim de um projeto, fixe a lista de axiomas num teste, como faz o episódio 30.
>>>

## Do modelo ao sistema
:::scene 260 O que a prova cobre
frame p 20 60 190 130 provado
tag m 115 125 modelo :green
frame s 270 60 190 130 rodando
tag r 365 125 sistema :dark
arrow -g 214,125 266,125
text n 240 225 são o mesmo?
step A prova fala do modelo | A função em Lean, com `Nat` sem limite, sem rede e sem disco.
step O sistema é outra coisa | Outra linguagem, inteiros de 64 bits, falha de energia, dois pedidos ao mesmo tempo.
  r :red
step A ligação é outra tarefa | Ou você roda o próprio código Lean, ou testa o sistema contra o modelo, ou prova a tradução. Diga qual foi.
  show g
  . r :blue
  . n = testado contra o modelo
:::
:::read
Está provado | A frase exata, com as hipóteses.
Está testado | O sistema contra o modelo, com entradas geradas.
É suposto | O compilador, as bibliotecas, a máquina, a rede.
:::
Escrever essas três listas junto do projeto é mais honesto, e mais útil, do que dizer “verificado”.

## `native_decide`: rápido, com um preço
`decide` calcula dentro do núcleo. Para contas grandes, `native_decide` compila e roda. Mas aí você passa a confiar também no compilador, e isso aparece nos axiomas:
:::run
theorem big : (List.range 10000).length = 10000 := by native_decide
#print axioms big
:::
