# O teste é quem confere por você
topic: Testes
> Sem compilador para conferir tipos, o teste vale em dobro. Um exemplo mostra que a função acerta *aqui*. Uma propriedade procura o lugar onde ela erra.

<<<
## Um exemplo
`deftest` dá nome ao teste e `is` confere uma afirmação.
:::code splits-known-bills
:::
---
## Vários exemplos
`are` repete a mesma conferência para cada linha da tabela.
:::code every-person-has-a-share
:::
>>>
:::run
(test/is (= 3 (+ 1 2)))
(test/is (= 4 (+ 1 2)))
:::
Quando falha, a mensagem mostra a conta que você escreveu e o que ela deu. Leia `expected` como “você afirmou” e `actual` como “aconteceu”.

## A função que perde centavos
Dividir 100 centavos por 3 pessoas: 33 para cada uma. E o centavo que sobra?
:::scene 270 100 centavos, 3 pessoas
tag all 240 45 100 :dark
tag a 110 130 33 :blue
tag b 240 130 33 :blue
tag c 370 130 33 :blue
arrow x 215,62 130,110
arrow y 240,62 240,110
arrow z 265,62 350,110
text sum 240 200 33 + 33 + 33 = 99
text verdict 240 240 falta 1 :red
step A divisão inteira descarta o resto | Cada um paga 33 e a soma dá 99.
step Ninguém percebe no exemplo redondo | Com 100 e 2 pessoas, o teste passa.
step O certo distribui a sobra | Os primeiros pagam um centavo a mais. Agora a soma fecha.
  a = 34 :green
  sum = 34 + 33 + 33 = 100
  verdict = fechou :green
:::
<<<
:::code split-wrong
:::
---
:::code split-bill
:::
>>>

## Uma propriedade: a regra que vale sempre
Em vez de escolher exemplos, escreva a regra: *as partes somam o todo*. A biblioteca `test.check` inventa centenas de entradas e tenta quebrá-la.
<<<
:::code parts-sum-to-the-whole;no-cent-is-lost
:::
---
:::run
(:pass? (check/quick-check 200 (parts-sum-to-the-whole split-bill) :seed 7))
(:pass? (check/quick-check 200 (parts-sum-to-the-whole split-wrong) :seed 7))
(smallest-failure split-wrong)
(smallest-failure split-bill)
:::
>>>
:::scene 240 Ela falha, depois encolhe
tag a 100 70 entrada grande :dark
tag b 260 70 menor :dark
tag c 400 70 mínima :dark
arrow x 198,70 217,70
arrow y 302,70 350,70
text t 240 170 achou uma falha
step Uma entrada sorteada quebra a regra | Ela costuma ser grande e confusa.
  a :red
step A biblioteca tenta entradas mais simples | E guarda as que ainda falham.
  b :red
  t = ainda falha?
step Para na menor possível | O par que aparece acima: total e número de pessoas. Dá para conferir de cabeça.
  c :red
  t = este é o caso para estudar
:::
O caso que ela achou vira um exemplo fixo, para o erro nunca voltar.

## Boas regras para procurar
:::read
Conservação | As partes somam o todo.
Ida e volta | Ler o que foi escrito devolve o original. É o teste do episódio 28.
Repetir não muda | Fazer duas vezes dá o mesmo que fazer uma.
A ordem não importa | Embaralhar a entrada não muda o total.
Duas versões iguais | A rápida dá o mesmo que a simples.
:::
A regra vem do problema, não do código. Se você copiar a conta da função para dentro do teste, os dois erram juntos.

## Rodar
<<<
:::run
(binding [check-test/*report-completion* false] (test/run-tests 'episode29))
:::
---
:::read
(run-tests 'nome) | No REPL, enquanto você trabalha.
clojure -M:test | Na linha de comando, com o projeto do episódio 28.
:::
>>>
Este episódio usa a biblioteca `test.check`. Salve este `deps.edn` na pasta do projeto, ao lado de `src`:
:::file deps.edn
:::

## O teste funciona?
Um teste que nunca falhou não provou nada. Estrague a função de propósito uma vez, veja o teste acusar e desfaça. Foi o que `split-wrong` fez aqui.
E lembre: passar em 200 entradas não é prova. É uma boa evidência. Prova para todas as entradas é o assunto da série de Lean.
