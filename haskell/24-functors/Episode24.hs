-- | Episode 24: functors.
module Main (main) where

-- | A sorted tree of any type.
data Tree a
  = Empty
  | Node (Tree a) a (Tree a)
  deriving (Show, Eq)

-- | Changes each value and keeps the shape.
instance Functor Tree where
  fmap change tree = case tree of
    Empty -> Empty
    Node left value right -> Node (fmap change left) (change value) (fmap change right)

leaf :: a -> Tree a
leaf value = Node Empty value Empty

sample :: Tree Int
sample = Node (leaf 100) 500 (leaf 800)

-- | One function that works inside any box.
withTax :: (Functor box) => box Int -> box Int
withTax = fmap (\price -> price + price `div` 10)

main :: IO ()
main = do
  print (withTax [100, 200])
  print (withTax (Just 100))
  print (withTax Nothing)
  print (withTax sample)
