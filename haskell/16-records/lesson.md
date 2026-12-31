# Dados com nome em cada parte
topic: Registros
> `Order "Ana" 2 2500` funciona, mas quem lembra o que é o 2? O registro dá nome a cada campo.

:::scene 290 Mudar um registro é criar outro
frame old 20 50 200 130 first
text c1 120 80 "Ana"
text i1 120 115 items 2
text t1 120 150 total 2500
frame -new 260 50 200 130 novo :blue
text -c2 360 80 "Ana"
text -i2 360 115 items 3 :blue
text -t2 360 150 total 2800 :blue
arrow -same 340,95 180,88
text state 240 235 addItem 300 first
step Um registro com três campos | Cliente, itens e total, cada um com seu nome.
step `addItem` cria um registro novo | Os campos mudados têm valores novos.
  show new i2 t2
step O que não mudou é compartilhado | O novo aponta para o mesmo `"Ana"`. O texto não foi copiado.
  show c2
  state = o texto é o mesmo
step O antigo continua valendo | Quem usava `first` não percebe nada. Não existe alteração escondida.
  old :green
:::
<<<
:::code Order;first
:::
---
:::run
receipt first
addItem 300 first
receipt first
:::
>>>
:::read
Order{customer = "Ana", ...} | Cria. A ordem dos campos não importa.
order.total | Lê um campo. Precisa da extensão `OverloadedRecordDot`, na primeira linha do arquivo.
total order | O jeito clássico: cada campo também é uma função.
order{total = 0} | Um registro novo, igual ao anterior, com `total` trocado.
:::
:::ways
Ler | Ponto e nome do campo. | receipt | receipt first
Trocar campos | Só escreva o que muda. | addItem | addItem 300 first
Separar no parâmetro | O padrão também funciona com nomes. | - | (\Order{total = amount} -> amount) first
Campo como função | Útil para passar adiante. | - | map total [first, addItem 300 first]
:::

## Campo esquecido
Ao criar, esquecer um campo gera só um aviso, e o programa cai quando alguém o usa. Por isso os avisos viram erros em projeto sério.
:::run
:set -Wall -Werror=missing-fields
!Order{customer = "Bia"}
:set -w
:::

## Uma armadilha: campo em tipo com vários casos
Se só um caso tem o campo, ler de outro caso derruba o programa. O GHC avisa com `-Wpartial-fields`. Deixe registros em tipos de um caso só e guarde o registro *dentro* do caso.
:::run
data Shape = Circle{radius :: Double} | Point
!radius Point
:::

## Por baixo dos panos: de que tamanho é
:::scene 200 Um `Order` em 64 bits
tag h 70 90 Order :dark
tag a 175 90 customer
tag b 285 90 items
tag c 390 90 total
text s 240 160 4 palavras = 32 bytes
step Um cabeçalho e três endereços | Cada parte ocupa uma palavra de 8 bytes. Os valores ficam em outro lugar da memória.
step Os nomes somem | `customer`, `items` e `total` existem para você e para o compilador. No programa pronto sobram posições: primeira, segunda, terceira.
  a = 1
  b = 2
  c = 3
:::
Copiar um registro para trocar um campo copia só esses endereços, por isso é barato.
