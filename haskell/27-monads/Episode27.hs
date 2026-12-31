-- | Episode 27: monads.
module Main (main) where

import Control.Monad (foldM)

-- | Takes money out, if there is enough.
withdraw :: Int -> Int -> Maybe Int
withdraw balance amount
  | amount <= balance = Just (balance - amount)
  | otherwise = Nothing

-- | Each step uses the result of the one before.
twoWithdrawals :: Int -> Maybe String
twoWithdrawals balance = do
  afterRent <- withdraw balance 700
  afterFood <- withdraw afterRent 200
  pure ("left: " ++ show afterFood)

-- | The same function, without the do notation.
twoWithdrawals' :: Int -> Maybe String
twoWithdrawals' balance =
  withdraw balance 700 >>= \afterRent ->
    withdraw afterRent 200 >>= \afterFood ->
      pure ("left: " ++ show afterFood)

-- | Any number of withdrawals. It stops at the first that does not fit.
withdrawAll :: Int -> [Int] -> Maybe Int
withdrawAll = foldM withdraw

-- | A calculation that also counts: it takes the counter and returns the new one.
newtype Counter a = Counter (Int -> (a, Int))

runCounter :: Counter a -> Int -> (a, Int)
runCounter (Counter run) = run

instance Functor Counter where
  fmap change (Counter run) = Counter $ \count ->
    let (value, after) = run count
     in (change value, after)

instance Applicative Counter where
  pure value = Counter $ \count -> (value, count)
  Counter runChange <*> Counter run = Counter $ \count ->
    let (change, middle) = runChange count
        (value, after) = run middle
     in (change value, after)

instance Monad Counter where
  Counter run >>= next = Counter $ \count ->
    let (value, middle) = run count
     in runCounter (next value) middle

-- | Gives the current number and moves to the next.
ticket :: Counter Int
ticket = Counter $ \count -> (count, count + 1)

-- | Numbers each name, with no counter in sight.
numbered :: [String] -> Counter [String]
numbered = traverse $ \name -> do
  number <- ticket
  pure (show number ++ ". " ++ name)

main :: IO ()
main = do
  print (map twoWithdrawals [1000, 800])
  print (map twoWithdrawals' [1000, 800])
  print (withdrawAll 1000 [100, 200, 300])
  print (runCounter (numbered ["ana", "bia"]) 1)
