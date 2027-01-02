# Dados com nome e com garantia
topic: Estruturas
> `structure` junta valores que andam juntos, como um record do Clojure. Mas um dos campos pode ser uma *prova*, e aí o valor errado não existe.

:::scene 260 Copiar mudando um campo
frame a 20 60 190 160 coffee
tag a1 115 100 "coffee" :dark
tag a2 115 145 1250 :dark
tag a3 115 190 true :dark
frame -b 270 60 190 160 o novo
tag -b1 365 100 "coffee" :dark
tag -b2 365 145 990 :blue
tag -b3 365 190 true :dark
arrow -go 214,145 266,145
step Um valor com três campos | Cada campo tem nome e tipo.
step `with` faz uma cópia | Os campos não citados são os mesmos.
  show go b
  . show b1 b2 b3
step O original continua igual | `coffee` ainda custa 1250.
  a :green
:::
<<<
:::code Product;coffee;Product.withPrice
:::
---
:::run
#eval coffee
#eval coffee.withPrice 990
#eval coffee.price
#eval coffee == coffee.withPrice 1250
:::
>>>
:::read
inStock : Bool := true | Um valor padrão. Pode ser omitido ao criar.
deriving Repr, BEq | Lean escreve sozinho como mostrar e como comparar com `==`.
{ product with ... } | Cópia com alguns campos trocados.
def Product.withPrice | Uma função dentro do nome do tipo. Por isso dá para chamar com ponto.
:::

## Um campo que é uma prova
Um percentual vai de 0 a 100. Em vez de confiar, o tipo exige.
<<<
:::code Percent;half
:::
---
:::run
#eval half.value
!def tooMuch : Percent := { value := 150, valid := by decide }
:::
`by decide` manda Lean decidir sozinho se a afirmação vale. Para 50, vale. Para 150, ele recusa.
>>>
:::scene 240 A porta de entrada
tag in1 60 80 50 :blue
tag in2 60 170 150 :blue
cube gate 210 125 ≤ 100 ? | of?
frame ok 330 45 130 70 Percent
tag -v 395 85 50 :green
tag -no 395 185 none :red
step Um número vem de fora | Ninguém sabe se ele serve.
step Cabe: vira `Percent` | O teste do `if h :` entrega a prova, e ela entra no valor.
  in1 :white
  . show v
step Não cabe: não vira nada | Sem prova, não há como montar o valor. Quem recebe um `Percent` não precisa conferir de novo.
  in2 :white
  . show no
:::
<<<
:::code Percent.of?
:::
---
:::run
#eval (Percent.of? 50).isSome
#eval (Percent.of? 150).isNone
:::
>>>
Em Clojure, a mesma garantia depende de alguém chamar a conferência. Aqui ela está no próprio tipo.

## Formas de criar e usar
:::ways
Com nomes | A ordem não importa. | - | #eval ({ price := 300, name := "tea" } : Product)
Com colchetes angulares | Pela ordem dos campos. Digite `\<` e `\>`. | - | #eval (⟨"tea", 300, false⟩ : Product)
Pelo construtor | Toda estrutura tem um, chamado `mk`. | - | #eval (Product.mk "tea" 300 true).name
Desmontar | `let` com a mesma forma. | - | #eval let ⟨name, price, _⟩ := coffee; s!"{name}: {price}"
Estender | Tudo o que o outro tem, e mais. | Gift | #eval ({ toProduct := coffee, message := "enjoy" } : Gift).price
:::

## Por baixo dos panos
Uma estrutura é um tipo com um único construtor. As funções de acesso, como `Product.price`, nascem com ela. A prova dentro de `Percent` é apagada ao compilar: sobra só o número.
:::run
#check Product.price
#check Percent.mk
:::
