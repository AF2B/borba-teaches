-- | Episode 01: names and functions.
module Main (main) where

-- Values --------------------------------------------------------------

-- | A name at the top of the file. The whole module sees it.
price :: Int
price = 10

-- | A name built from another name.
total :: Int
total = price + shipping
 where
  shipping = 2

-- | The same value, with the local name written first.
totalWithLet :: Int
totalWithLet =
  let shipping = 2
   in price + shipping

-- | Two names from one pair.
smallest, largest :: Int
(smallest, largest) = (1, 99)

-- Functions -----------------------------------------------------------

-- | An equation: name, parameter, body.
double :: Int -> Int
double n = n * 2

-- | Two parameters.
add :: Int -> Int -> Int
add a b = a + b

-- | 'add' with only the first value filled in.
addThree :: Int -> Int
addThree = add 3

-- | One equation for each shape of the input.
describe :: Int -> String
describe 0 = "empty"
describe 1 = "one item"
describe n = show n ++ " items"

-- | Guards: the first true condition wins.
size :: Int -> String
size n
  | n < 10 = "small"
  | n < 100 = "medium"
  | otherwise = "large"

-- | Two functions joined: 'addThree' runs first, then 'double'.
addThenDouble :: Int -> Int
addThenDouble = double . addThree

-- | An operator is a function with a symbol for a name.
(|+|) :: Int -> Int -> Int
a |+| b = abs a + abs b

-- | Sample input for the examples that need a list.
quantities :: [Int]
quantities = [1, 2, 3]

main :: IO ()
main = do
  print total
  print totalWithLet
  print (smallest, largest)
  print (double 5)
  print (add 3 4)
  print (addThree 4)
  print (map (\n -> n * 2 + 1) quantities)
  print (map (* 2) quantities)
  putStrLn (describe 3)
  putStrLn (size 42)
  print (addThenDouble 4)
  print ((-3) |+| 4)
