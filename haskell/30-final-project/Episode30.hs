{-# LANGUAGE OverloadedStrings #-}

-- | Episode 30: a whole program. It reads orders, refuses the bad lines, and
-- prints the total of each customer.
module Main (main) where

import Control.Exception (IOException, try)
import Data.Char (isDigit)
import Data.Either (partitionEithers)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as TextIO
import Data.Text.Read qualified as Read

-- Domain ----------------------------------------------------------------

-- | An amount in cents. It is unbounded: an Int would wrap silently.
newtype Cents = Cents Integer
  deriving (Show, Eq, Ord)

instance Semigroup Cents where
  Cents one <> Cents other = Cents (one + other)

instance Monoid Cents where
  mempty = Cents 0

data Order = Order
  { customer :: Text
  , amount :: Cents
  }
  deriving (Show, Eq)

data Reason
  = WrongShape
  | MissingCustomer
  | BadAmount Text
  deriving (Show, Eq)

-- | A refused line, with its number in the file.
data Refusal = Refusal Int Reason
  deriving (Show, Eq)

-- Reading ---------------------------------------------------------------

maximumDigits :: Int
maximumDigits = 15

parseAmount :: Text -> Either Reason Cents
parseAmount text
  | Text.null text || Text.length text > maximumDigits || not (Text.all isDigit text) = bad
  | otherwise = either (const bad) (Right . Cents . fst) (Read.decimal text)
 where
  bad = Left (BadAmount text)

parseOrder :: Text -> Either Reason Order
parseOrder line = case map Text.strip (Text.splitOn "," line) of
  [name, amountText]
    | Text.null name -> Left MissingCustomer
    | otherwise -> Order name <$> parseAmount amountText
  _ -> Left WrongShape

-- | Every line is an order or a refusal. None disappears.
parseAll :: Text -> ([Refusal], [Order])
parseAll content = partitionEithers (zipWith numbered [1 ..] (Text.lines content))
 where
  numbered number line = either (Left . Refusal number) Right (parseOrder line)

-- Rules -----------------------------------------------------------------

totals :: [Order] -> Map Text Cents
totals orders = Map.fromListWith (<>) [(customer order, amount order) | order <- orders]

-- Writing ---------------------------------------------------------------

renderCents :: Cents -> Text
renderCents (Cents value) = Text.show whole <> "." <> Text.justifyRight 2 '0' (Text.show rest)
 where
  (whole, rest) = value `divMod` 100

renderReason :: Reason -> Text
renderReason reason = case reason of
  WrongShape -> "expected 'customer, cents'"
  MissingCustomer -> "the customer is missing"
  BadAmount text -> "bad amount: " <> text

report :: ([Refusal], [Order]) -> Text
report (refusals, orders) =
  Text.unlines $
    [name <> ": " <> renderCents total | (name, total) <- Map.toList (totals orders)]
      <> [ "line " <> Text.show number <> " refused, " <> renderReason reason
         | Refusal number reason <- refusals
         ]

-- Checks ----------------------------------------------------------------

-- | Nothing is lost: the customer totals add up to the sum of the orders.
conservesMoney :: [Order] -> Bool
conservesMoney orders = mconcat (Map.elems (totals orders)) == foldMap amount orders

-- | Every list of up to three small orders, so the check is exhaustive.
smallCases :: [[Order]]
smallCases = concatMap (\size -> traverse (const orders) [1 .. size]) [0 .. 3 :: Int]
 where
  orders = [Order name (Cents value) | name <- ["ana", "bia"], value <- [0, 1, 99]]

-- Border ----------------------------------------------------------------

main :: IO ()
main = do
  result <- try (TextIO.readFile "orders.csv") :: IO (Either IOException Text)
  case result of
    Left _ -> putStrLn "orders.csv could not be read"
    Right content -> TextIO.putStr (report (parseAll content))
  putStrLn
    (show (length smallCases) ++ " cases, money conserved: " ++ show (all conservesMoney smallCases))
