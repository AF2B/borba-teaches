-- | Episode 10: functions that take functions.
module Main (main) where

-- | The library map, written by hand.
transform :: (a -> b) -> [a] -> [b]
transform _ [] = []
transform change (first : rest) = change first : transform change rest

-- | The library filter, written by hand.
keep :: (a -> Bool) -> [a] -> [a]
keep _ [] = []
keep wanted (first : rest)
  | wanted first = first : keep wanted rest
  | otherwise = keep wanted rest

-- | Uses the same function two times.
twice :: (a -> a) -> a -> a
twice change value = change (change value)

-- | Returns a function that remembers the limit.
atMost :: Int -> Int -> Bool
atMost limit value = value <= limit

prices :: [Int]
prices = [1250, 300, 990]

main :: IO ()
main = do
  print (transform (* 2) prices)
  print (keep (atMost 1000) prices)
  print (twice (+ 3) (length prices))
  print (zipWith (*) prices [1, 2, 3])
