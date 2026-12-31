-- | Episode 17: recursive types.
module Main (main) where

-- | An arithmetic expression. The type mentions itself.
data Expression
  = Number Int
  | Add Expression Expression
  | Multiply Expression Expression
  deriving (Show, Eq)

-- | Calculates the result. The code follows the shape of the type.
evaluate :: Expression -> Int
evaluate expression = case expression of
  Number value -> value
  Add left right -> evaluate left + evaluate right
  Multiply left right -> evaluate left * evaluate right

-- | Writes the expression back as text.
render :: Expression -> String
render expression = case expression of
  Number value -> show value
  Add left right -> "(" ++ render left ++ " + " ++ render right ++ ")"
  Multiply left right -> render left ++ " * " ++ render right

-- | A sorted tree: smaller values on the left, bigger ones on the right.
data Tree
  = Empty
  | Node Tree Int Tree
  deriving (Show, Eq)

insert :: Int -> Tree -> Tree
insert new tree = case tree of
  Empty -> Node Empty new Empty
  Node left value right
    | new < value -> Node (insert new left) value right
    | new > value -> Node left value (insert new right)
    | otherwise -> tree

toList :: Tree -> [Int]
toList tree = case tree of
  Empty -> []
  Node left value right -> toList left ++ [value] ++ toList right

sample :: Expression
sample = Multiply (Number 2) (Add (Number 3) (Number 4))

main :: IO ()
main = do
  putStrLn (render sample)
  print (evaluate sample)
  print (toList (foldr insert Empty [5, 2, 8, 1, 9]))
