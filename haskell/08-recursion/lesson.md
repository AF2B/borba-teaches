# Repetir é resolver um problema menor
topic: Recursão
> Haskell não tem `for` nem `while`. Para repetir, a função chama a si mesma com uma entrada menor, até chegar num caso que se responde sozinho.

:::scene 300 `total [5, 3, 2]`
tag a 110 40 total [5,3,2] :dark
tag -b 180 100 5 + total [3,2] :dark
tag -c 250 160 3 + total [2] :dark
tag -d 320 220 2 + total [] :dark
text -z 320 268 total [] = 0
step O problema inteiro | Somar três números. Ainda é grande.
step Tira um, sobra menor | A soma é o 5 mais a soma do resto. O mesmo problema, com uma lista menor.
  show b
step De novo, e de novo | Cada chamada espera a resposta da seguinte.
  show c
  . show d
step O caso base responde | A lista vazia soma 0. Aqui a descida termina.
  show z
step As respostas voltam | 2 + 0 dá 2. Depois 3 + 2 dá 5. Depois 5 + 5 dá 10.
  hide z
  d = 2 :blue
  . c = 5 :blue
  . b = 10 :blue
  . a = 10 :blue
:::
<<<
:::code total
:::
---
:::run
total [5, 3, 2]
total []
:::
>>>

## A receita, sempre igual
:::read
1. Caso base | A menor entrada possível, com resposta direta. Em lista, quase sempre `[]`.
2. Um passo | Separe um pedaço e chame a função com o que sobrou.
3. Junte | Combine o pedaço com a resposta do resto.
:::
Confie na chamada menor. Ao escrever `total rest`, suponha que ela já funciona e pense só em como usar a resposta. É o mesmo raciocínio da indução na matemática.

## Quatro formatos que se repetem
:::ways
Reduzir a um valor | A lista entra e sai um número. | total
Construir a partir de um número | O número diminui e a lista cresce. | countdown | countdown 3
Transformar cada item | Sai uma lista do mesmo tamanho. | addTax | addTax [100, 250]
Andar em duas listas | Para quando a menor acaba. | pairUp | pairUp ["coffee", "bread"] [1250, 300, 990]
:::

## Por baixo dos panos: contas esperando na pilha
:::scene 270 Quem espera ocupa espaço
frame stack 150 40 180 180 pilha
tag -one 240 195 5 + ? :dark
tag -two 240 150 3 + ? :dark
tag -three 240 105 2 + ? :dark
tag -r 410 105 0 :blue
step Cada chamada deixa uma conta aberta | `5 + ?` não termina enquanto `?` não chega. Ela fica guardada na pilha.
  show one
step A pilha cresce com a lista | Três itens, três contas guardadas. Um milhão de itens, um milhão de contas.
  show two
  . show three
step O caso base começa a esvaziar | Cada resposta libera a conta de cima.
  show r
  . hide three
  . r = 2
step Até sobrar uma resposta | A pilha fica vazia e o resultado é 10.
  hide two
  r = 5
  . hide one
  . r = 10
:::
A pilha do GHC é grande: por padrão, até 80% da memória. A lista precisa ser enorme para estourar, mas guardar um milhão de contas custa tempo e memória. O próximo episódio resolve isso.

## Sem caso base, não termina
`loop n = n + loop (n + 1)` nunca fica menor, então nunca responde. Antes de rodar, pergunte: *o que diminui a cada chamada?*
