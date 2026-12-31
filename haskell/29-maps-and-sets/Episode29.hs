-- | Episode 29: maps and sets.
module Main (main) where

import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Set (Set)
import Data.Set qualified as Set

-- | How many of each product we have.
stock :: Map String Int
stock = Map.fromList [("coffee", 10), ("tea", 3), ("bread", 0)]

-- | The total sold of each product. Repeated keys are added.
soldByProduct :: [(String, Int)] -> Map String Int
soldByProduct = Map.fromListWith (+)

-- | Takes sold items out of the stock, never below zero.
afterSales :: Map String Int -> Map String Int -> Map String Int
afterSales = Map.differenceWith (\have sold -> Just (max 0 (have - sold)))

-- | Products that were sold but are not in the stock.
unknown :: Map String Int -> Set String
unknown sold = Map.keysSet sold `Set.difference` Map.keysSet stock

main :: IO ()
main = do
  let sold = soldByProduct [("coffee", 2), ("tea", 1), ("coffee", 3), ("cake", 1)]
  print sold
  print (afterSales stock sold)
  print (unknown sold)
  print (Map.lookup "tea" stock)
