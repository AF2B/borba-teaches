-- | Episode 19: Maybe.
module Main (main) where

import Data.Maybe (fromMaybe, mapMaybe)
import Text.Read (readMaybe)

-- | The price of a product, if we sell it.
priceOf :: String -> Maybe Int
priceOf product' = lookup product' [("coffee", 1250), ("bread", 300)]

-- | The first value of a list, without the crash.
firstOf :: [a] -> Maybe a
firstOf [] = Nothing
firstOf (first : _) = Just first

-- | Both cases have an answer.
priceTag :: String -> String
priceTag product' = case priceOf product' of
  Just price -> product' ++ ": " ++ show price
  Nothing -> product' ++ ": not sold here"

-- | Two steps that can fail: each one runs only if the one before worked.
priceOfFirst :: [String] -> Maybe Int
priceOfFirst cart = firstOf cart >>= priceOf

-- | Keeps only the texts that are numbers.
numbers :: [String] -> [Int]
numbers = mapMaybe readMaybe

main :: IO ()
main = do
  mapM_ (putStrLn . priceTag) ["coffee", "tea"]
  print (priceOfFirst ["bread", "coffee"])
  print (priceOfFirst [])
  print (numbers ["10", "ten", "30"])
  print (fromMaybe 0 (priceOf "tea"))
