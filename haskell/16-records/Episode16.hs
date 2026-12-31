{-# LANGUAGE OverloadedRecordDot #-}

-- | Episode 16: records.
module Main (main) where

-- | An order, with a name for each part.
data Order = Order
  { customer :: String
  , items :: Int
  , total :: Int
  }
  deriving (Show, Eq)

-- | Builds a record by naming the fields.
first :: Order
first = Order{customer = "Ana", items = 2, total = 2500}

-- | Reads fields with a dot.
receipt :: Order -> String
receipt order = order.customer ++ ": " ++ show order.total

-- | Makes a new order with one field changed.
addItem :: Int -> Order -> Order
addItem price order = order{items = order.items + 1, total = order.total + price}

main :: IO ()
main = do
  putStrLn (receipt first)
  print (addItem 300 first)
  putStrLn (receipt first)
