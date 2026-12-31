-- | Episode 08: recursion.
module Main (main) where

-- | The sum of a list: the first value plus the sum of the rest.
total :: [Int] -> Int
total [] = 0
total (first : rest) = first + total rest

-- | Counts down to zero.
countdown :: Int -> [Int]
countdown n
  | n < 0 = []
  | otherwise = n : countdown (n - 1)

-- | Builds a new list, changing each value.
addTax :: [Int] -> [Int]
addTax [] = []
addTax (first : rest) = first + first `div` 10 : addTax rest

-- | Walks through two lists at the same time.
pairUp :: [String] -> [Int] -> [(String, Int)]
pairUp (name : names) (price : prices) = (name, price) : pairUp names prices
pairUp _ _ = []

main :: IO ()
main = do
  print (total [5, 3, 2])
  print (countdown 3)
  print (addTax [100, 250])
  print (pairUp ["coffee", "bread"] [1250, 300, 990])
