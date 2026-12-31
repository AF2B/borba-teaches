-- | Episode 28: a program made of modules.
module Main (main) where

import Data.Maybe (fromMaybe)
import Shop.Price (Price)
import Shop.Price qualified as Price

-- | The sum of the prices that could be read.
total :: [String] -> Price
total = foldMap (fromMaybe mempty . Price.parse)

main :: IO ()
main = do
  putStrLn (Price.render (total ["12.50", "3.05"]))
  print (fmap Price.render (Price.parse "12.5"))
