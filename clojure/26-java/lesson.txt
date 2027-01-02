# Trinta anos de bibliotecas ao alcance
topic: Java por dentro
> O Clojure roda na JVM, a máquina virtual do Java. Datas, arquivos, rede, criptografia: o que existe lá, você chama daqui, com a mesma regra de escrita. A ação vem primeiro.

:::scene 260 Do seu texto ao processador
tag src 80 60 seu código :dark
tag comp 240 60 compilador :dark
tag byte 400 60 bytecode :dark
tag jvm 400 150 JVM :dark
tag cpu 240 150 processador :dark
tag java 400 225 bibliotecas :blue
arrow a 153,60 167,60
arrow b 314,60 338,60
arrow c 400,78 400,130
arrow d 368,150 322,150
arrow e 400,207 400,169
step O Clojure compila na hora | Cada forma que você escreve vira bytecode, o mesmo formato que o Java gera.
  src :blue
  . comp :blue
  . byte :blue
step A JVM executa | O que roda muito, ela traduz para instruções do processador enquanto o programa anda.
  jvm :green
  . cpu :green
step As bibliotecas do Java estão ao lado | Uma função do Clojure é um objeto Java. Um texto do Clojure *é* um `String` do Java. Não há conversão.
:::

## Chamar
:::ways
Método de um objeto | Ponto, nome, objeto, argumentos. | - | (.toUpperCase "abc")
Função de uma classe | Classe, barra, nome. | - | (Math/sqrt 16)
Valor fixo de uma classe | Sem parênteses. | - | Long/MAX_VALUE
Criar um objeto | O nome da classe com um ponto no fim. | - | (StringBuilder. "abc")
Vários passos | `..` encadeia métodos. | - | (.. "  abc  " trim toUpperCase (concat "!"))
Mexer num objeto | `doto` chama vários métodos e devolve o objeto. | - | (str (doto (StringBuilder.) (.append "a") (.append "b")))
Como função | Desde a versão 1.12, um método pode ser passado adiante. | - | (map String/.toUpperCase ["a" "b"])
:::

## Datas: use as do Java
O pacote `java.time` já vem pronto, é bem feito e imutável, como tudo aqui.
<<<
:::code days-between
:::
:::code last-day
:::
:::code next-workday
:::
---
:::run
(str (LocalDate/of 2027 1 1))
(str (.plusMonths (LocalDate/of 2027 1 31) 1))
(days-between (LocalDate/of 2026 12 25) (LocalDate/of 2027 1 1))
(str (last-day 2028 2))
(str (next-workday (LocalDate/of 2027 1 1)))
!(LocalDate/of 2027 2 30)
:::
>>>
Repare em 31 de janeiro mais um mês: não existe 31 de fevereiro, então vira o último dia. Se a sua regra for outra, escreva a sua.
Os nomes das classes vêm do `(:import ...)`, no começo do arquivo.

## Por baixo dos panos: a dica de tipo
`^String` antes do nome é uma dica para o compilador. Sem ela, ele não sabe de que classe é o objeto e precisa *procurar o método quando o programa roda*. Isso se chama reflexão.
:::scene 260 Um milhão de chamadas a `.toUpperCase`
text a 110 45 sem dica
tag a1 90 100 que classe? :dark
tag a2 250 100 procurar :dark
tag a3 400 100 chamar :dark
arrow x 168,100 188,100
arrow y 312,100 350,100
text b 110 170 com ^String
tag b1 90 215 String :dark
tag b3 400 215 chamar :blue
arrow z 138,215 350,215
text -ta 400 45 2030 ms :red
text -tb 400 170 57 ms :green
step Sem a dica | A cada chamada, o programa descobre a classe e procura um método com aquele nome.
step Com a dica | O compilador já sabe o método e gera a chamada direta.
step A diferença, medida | Cerca de 35 vezes, neste caso. Num laço grande, isso aparece. Numa chamada por segundo, não.
  show ta
  . show tb
:::
<<<
:::code shout
:::
---
:::run
(shout "sale")
(set! *warn-on-reflection* true)
(defn no-hint [text] (.toUpperCase text))
:::
>>>
Com `*warn-on-reflection*` ligado, o compilador avisa onde falta a dica. Deixe ligado em todo arquivo que chama Java.
Medida feita com Clojure 1.12.6 e Java 25 num i5-12400F.

## Dois cuidados
<<<
### Objeto do Java pode mudar
Um `ArrayList` não é um vetor: quem recebe pode alterar. Use só na conversa com a biblioteca que o pede.
:::code java-list
:::
---
### Coleção do Clojure já é coleção do Java
Um vetor serve direto onde a biblioteca pede uma lista para *ler*.
:::run
(instance? java.util.List [1 2 3])
(instance? java.util.Map {:a 1})
(String/join ", " ["a" "b"])
(vec (java-list [1 2 3]))
:::
>>>
