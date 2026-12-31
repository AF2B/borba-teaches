-- | Episode 11: folds.
module Main (main) where

prices :: [Int]
prices = [5, 3, 2]

-- | Reduces a list to a number, from left to right.
total :: [Int] -> Int
total = foldl' (+) 0

-- | The biggest value, or the starting one.
highest :: Int -> [Int] -> Int
highest = foldl' max

-- | Rebuilds the list, so map is a fold too.
doubled :: [Int] -> [Int]
doubled = foldr (\price rest -> price * 2 : rest) []

-- | Stops at the first value that answers the question.
hasFree :: [Int] -> Bool
hasFree = foldr (\price rest -> price == 0 || rest) False

main :: IO ()
main = do
  print (total prices)
  print (highest 0 prices)
  print (doubled prices)
  print (hasFree [5, 0, undefinedPrice])
 where
  undefinedPrice = 1 `div` 0
