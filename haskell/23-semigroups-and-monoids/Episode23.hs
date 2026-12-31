-- | Episode 23: semigroups and monoids.
module Main (main) where

-- | What we want to know about a group of orders.
data Summary = Summary
  { count :: Int
  , total :: Integer
  , largest :: Integer
  }
  deriving (Show, Eq)

-- | Joining two summaries gives the summary of both groups.
instance Semigroup Summary where
  one <> other =
    Summary
      { count = count one + count other
      , total = total one + total other
      , largest = max (largest one) (largest other)
      }

-- | The summary of no orders changes nothing when joined.
instance Monoid Summary where
  mempty = Summary{count = 0, total = 0, largest = 0}

-- | The summary of one order. Amounts are never negative.
single :: Integer -> Summary
single amount = Summary{count = 1, total = amount, largest = amount}

summarize :: [Integer] -> Summary
summarize = foldMap single

main :: IO ()
main = do
  print (summarize [500, 1250, 300])
  print (summarize [500] <> summarize [1250, 300])
  print (summarize [])
  putStrLn ("strong " <> "coffee")
