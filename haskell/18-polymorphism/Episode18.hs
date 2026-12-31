-- | Episode 18: polymorphism.
module Main (main) where

-- | Works for a pair of any two types.
swap :: (a, b) -> (b, a)
swap (one, other) = (other, one)

-- | A container that does not care about what it holds.
data Box a = Box String a
  deriving (Show, Eq)

open :: Box a -> a
open (Box _ content) = content

-- | Changes what is inside, maybe to another type.
mapBox :: (a -> b) -> Box a -> Box b
mapBox change (Box label content) = Box label (change content)

-- | Splits a list by position. The type a is the same everywhere.
splitHalf :: [a] -> ([a], [a])
splitHalf list = splitAt (length list `div` 2) list

main :: IO ()
main = do
  print (swap (1 :: Int, "one"))
  print (open (Box "price" (1250 :: Int)))
  print (mapBox length (Box "name" "coffee"))
  print (splitHalf "haskell")
