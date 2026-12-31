-- | Episode 12: ranges, comprehensions and list tools.
module Main (main) where

import Data.List (group, sort, sortOn)
import Data.Ord (Down (Down))

-- | Keeps the even numbers and squares them.
evenSquares :: Int -> [Int]
evenSquares limit = [n * n | n <- [1 .. limit], even n]

-- | Every combination of two lists.
menu :: [String] -> [String] -> [String]
menu sizes drinks = [size ++ " " ++ drink | size <- sizes, drink <- drinks]

-- | Only the pairs that match the shape stay.
paidNames :: [(String, Bool)] -> [String]
paidNames orders = [name | (name, True) <- orders]

-- | The biggest first.
ranking :: [(String, Int)] -> [(String, Int)]
ranking = sortOn (Down . snd)

-- | How many times each letter appears.
frequency :: String -> [(Char, Int)]
frequency text = [(letter, length same) | same@(letter : _) <- group (sort text)]

main :: IO ()
main = do
  print (evenSquares 6)
  mapM_ putStrLn (menu ["small", "large"] ["tea", "coffee"])
  print (paidNames [("ana", True), ("bia", False)])
  print (ranking [("tea", 3), ("coffee", 9)])
  print (frequency "banana")
