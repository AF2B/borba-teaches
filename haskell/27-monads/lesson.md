# O próximo passo depende do anterior
topic: Monad
> `Maybe`, `Either`, lista e `IO` têm algo em comum: dá para ligar um passo no outro, e a ligação cuida do resto. Essa ligação é `>>=`, e o nome do contrato é `Monad`.

:::scene 260 `twoWithdrawals 800`
cube one 90 106 - 700
cube two 300 106 - 200
arrow a 148,106 242,106
arrow b 358,106 414,106
tag balance 90 25 800 :blue
tag -mid 195 60 100 :blue
tag -end 445 106 ? :dark
text note 240 220 e se faltar dinheiro?
step O primeiro saque cabe | 800 menos 700 deixa 100. O valor segue para o próximo passo.
  show mid
step O segundo não cabe | O passo recebeu 100 e queria tirar 200. A resposta é `Nothing`.
  two :red
step A ligação decide o que fazer | Em `Maybe`, `>>=` para tudo no primeiro `Nothing`. O código do saque não trata disso.
  show end
  end = - :red
  note = resultado: Nothing
:::
<<<
:::code twoWithdrawals
:::
---
:::code twoWithdrawals'
:::
>>>
As duas são a mesma função. O `do` é só escrita: cada `<-` vira um `>>=` com uma função que dá nome ao valor.
:::run
twoWithdrawals 1000
twoWithdrawals 800
withdrawAll 1000 [100, 200, 300]
withdrawAll 1000 [900, 200, 5]
:::

## O mesmo `>>=`, um sentido em cada tipo
:::read
Maybe | Para no primeiro `Nothing`.
Either problema | Para no primeiro `Left` e guarda o motivo.
[a] | Continua com *cada* item e junta os resultados.
IO | Executa um depois do outro, na ordem.
:::
:::run
[1, 2, 3] >>= \n -> [n, n * 10]
do { size <- ["S", "L"]; drink <- ["tea", "coffee"]; pure (size ++ " " ++ drink) }
:type (>>=)
:::

## Um monad feito em casa
E se cada passo precisar de um contador? Sem mutação, o contador entra e sai de cada função. `Counter` esconde essa passagem.
:::scene 250 O contador passa por dentro
cube a 90 110 ticket
cube b 240 110 ticket
cube c 390 110 ticket
arrow x 148,125 182,125
arrow y 298,125 332,125
text s 90 215 conta: 1
tag -n1 90 25 1 :blue
tag -n2 240 25 2 :blue
tag -n3 390 25 3 :blue
step Cada `ticket` faz duas coisas | Entrega o número atual e passa adiante o próximo.
  show n1
  . s = conta: 2
step O seguinte recebe a conta nova | Quem liga os dois é o `>>=`. Você não escreve essa passagem.
  s @ 240 215
  show n2
  . s = conta: 3
step Parece variável, mas não é | Nada mudou de valor. Cada passo recebeu um número e devolveu outro.
  s @ 390 215
  show n3
  . s = conta: 4
:::
<<<
:::code Counter;instance Monad Counter
:::
---
:::code ticket;numbered
:::
:::run
runCounter (numbered ["ana", "bia"]) 1
fst (runCounter (numbered ["x", "y"]) 10)
:::
>>>
Pronto e mais completo, isso se chama `State`, na biblioteca `transformers`.

## As três leis
:::read
pure x >>= f  ==  f x | Embrulhar e ligar é o mesmo que chamar.
m >>= pure  ==  m | Terminar com `pure` não muda nada.
(m >>= f) >>= g  ==  m >>= (\x -> f x >>= g) | O agrupamento não importa.
:::
A primeira e a segunda dizem que `pure` não faz nada escondido. A terceira é o que permite tirar um pedaço de um `do` e transformar em função sem medo.

## Não use mais força do que precisa
Do mais fraco ao mais forte: `Functor`, `Applicative`, `Monad`. Se os passos não dependem um do outro, `Applicative` basta e pode dar mais, como juntar todos os erros do episódio 25. Com `>>=` isso é impossível: sem o primeiro valor, não existe segundo passo.
