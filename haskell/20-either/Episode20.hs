-- | Episode 20: Either.
module Main (main) where

import Data.Char (isDigit)

-- | Every reason for refusing an order line.
data Problem
  = MissingName
  | NotANumber String
  | QuantityOutOfRange String
  deriving (Show, Eq)

data Line = Line String Int
  deriving (Show, Eq)

checkName :: String -> Either Problem String
checkName "" = Left MissingName
checkName name = Right name

checkQuantity :: String -> Either Problem Int
checkQuantity text
  | null text || not (all isDigit text) = Left (NotANumber text)
  | length text > 3 || quantity == 0 = Left (QuantityOutOfRange text)
  | otherwise = Right quantity
 where
  quantity = foldl' (\number digit -> number * 10 + fromEnum digit - fromEnum '0') 0 text

-- | Runs the checks in order and stops at the first problem.
parseLine :: String -> String -> Either Problem Line
parseLine nameText quantityText = do
  name <- checkName nameText
  quantity <- checkQuantity quantityText
  pure (Line name quantity)

-- | The message for people lives in one place.
explain :: Problem -> String
explain problem = case problem of
  MissingName -> "the product has no name"
  NotANumber text -> "not a number: " ++ show text
  QuantityOutOfRange _ -> "the quantity must be from 1 to 999"

main :: IO ()
main = do
  print (parseLine "coffee" "2")
  mapM_
    (putStrLn . either explain show)
    [parseLine "" "2", parseLine "tea" "two", parseLine "tea" "0"]
