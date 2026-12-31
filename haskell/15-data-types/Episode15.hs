-- | Episode 15: your own types.
module Main (main) where

-- | The only states an order can have.
data Status = Pending | Paid | Shipped
  deriving (Show, Eq, Ord, Enum, Bounded)

-- | Each way of paying carries its own data.
data Payment
  = Cash
  | Card String Int
  | Transfer String
  deriving (Show, Eq)

-- | One answer for each state. A new state makes this stop compiling.
statusLabel :: Status -> String
statusLabel status = case status of
  Pending -> "waiting for payment"
  Paid -> "ready to ship"
  Shipped -> "on its way"

-- | Reaches the data inside each case.
describe :: Payment -> String
describe payment = case payment of
  Cash -> "cash"
  Card brand installments -> brand ++ " in " ++ show installments ++ "x"
  Transfer bank -> "transfer from " ++ bank

main :: IO ()
main = do
  mapM_ (putStrLn . statusLabel) [minBound .. maxBound]
  mapM_ (putStrLn . describe) [Cash, Card "Visa" 3, Transfer "Acme Bank"]
  print (Pending < Shipped)
