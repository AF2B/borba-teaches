# Mudar o conteúdo sem abrir a caixa
topic: Functor
> `map` muda os itens de uma lista. `fmap` faz o mesmo com qualquer estrutura que guarda valores: `Maybe`, `Either`, árvore, ação. A forma fica, o conteúdo muda.

:::scene 300 `fmap (+ 1)` em três caixas
tag f 240 35 (+ 1) :blue
frame a 20 100 130 150 [Int]
tag a1 85 135 3
tag a2 85 180 7
text a3 85 225 []
frame b 175 100 130 150 Maybe
tag b1 240 175 4
frame c 330 100 130 150 Maybe
tag c1 395 175 Nothing :ghost
step A mesma função para todas | `fmap` recebe a função e a caixa.
step Na lista, muda cada item | Continua com dois itens, na mesma ordem.
  a1 = 4 :blue
  a2 = 8 :blue
step No `Just`, muda o valor | Continua sendo `Just`.
  b1 = 5 :blue
step No `Nothing`, nada a fazer | Não havia valor. Continua `Nothing`, e não é erro.
  c :white
:::
:::run
fmap (+ 1) [3, 7]
fmap (+ 1) (Just 4)
fmap (+ 1) Nothing
fmap (+ 1) (Right 4 :: Either String Int)
fmap (+ 1) (Left "failed" :: Either String Int)
(+ 1) <$> Just 4
:::
`<$>` é o `fmap` escrito no meio. Leia `f <$> caixa` como `f $ valor`, só que dentro da caixa.

## Ensinar isso ao seu tipo
<<<
:::code Tree;instance Functor Tree
:::
---
:::run
fmap (* 10) sample
fmap show sample
:::
A instância é para `Tree`, sem o `Int`. Quem é functor é a caixa, não a caixa cheia.
>>>
O GHC sabe escrever esta instância sozinho: `deriving (Functor)`. Escrever uma vez à mão mostra que não há mistério.

## Uma função para qualquer caixa
<<<
:::code withTax
:::
---
:::run
withTax [100, 200]
withTax (Just 100)
withTax sample
:::
>>>
`box` é uma variável, mas de um tipo que ainda espera outro. O GHC chama isso de *kind*. `* -> *` quer dizer “me dê um tipo e eu devolvo um tipo”:
:::run
:kind Int
:kind Maybe
:kind Maybe Int
!:kind Maybe Maybe
:::

## As duas leis
:::read
fmap id x  ==  x | Não mudar nada não muda nada.
fmap (f . g) x  ==  fmap f (fmap g x) | Duas mudanças seguidas são uma mudança só.
:::
:::scene 220 Uma instância que quebra a lei
frame before 20 70 180 90 antes
tag a 70 115 1
tag b 145 115 2
frame after 280 70 180 90 depois de fmap id
tag c 330 115 1
tag d 405 115 2
arrow go 204,115 276,115
text verdict 240 195 igual: a lei vale :green
step O esperado | `id` não muda valores. A saída é igual à entrada.
step Uma instância errada | Imagine um `fmap` que inverte a lista enquanto aplica a função. O tipo aceita.
  c = 2 :red
  d = 1 :red
  verdict = diferente: lei quebrada :red
step Por que importa | Quem usa `fmap` conta com a forma intacta. O compilador não confere: a lei se testa.
:::
A segunda lei é o que permite ao GHC juntar dois `map` num só, como no episódio 14.

## Onde você vai usar
:::ways
Resultado que pode faltar | Muda o valor sem tratar a ausência agora. | - | fmap length (lookup 1 [(1, "coffee")])
Resultado que pode falhar | O problema passa intacto. | - | fmap (* 2) (Left "no stock" :: Either String Int)
Trocar tudo por um valor fixo | `<$` ignora o conteúdo antigo. | - | 0 <$ [5, 6, 7]
Resultado de uma ação | `fmap` também funciona com `IO`, no episódio 26. | - | fmap length (pure "coffee" :: IO String)
:::
