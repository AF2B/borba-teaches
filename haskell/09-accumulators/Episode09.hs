-- | Episode 09: accumulators and strict evaluation.
module Main (main) where

-- | Leaves one open addition for each value.
total :: [Int] -> Int
total [] = 0
total (first : rest) = first + total rest

-- | Carries the partial result. The bang asks for the number right away.
fastTotal :: [Int] -> Int
fastTotal = go 0
 where
  go !partial [] = partial
  go !partial (first : rest) = go (partial + first) rest

-- | Two accumulators in one walk.
sumAndCount :: [Int] -> (Int, Int)
sumAndCount = go 0 0
 where
  go !partial !count [] = (partial, count)
  go !partial !count (first : rest) = go (partial + first) (count + 1) rest

-- | An accumulator that is a list comes out reversed.
backwards :: [a] -> [a]
backwards = go []
 where
  go done [] = done
  go done (first : rest) = go (first : done) rest

main :: IO ()
main = do
  print (total [1 .. 1000])
  print (fastTotal [1 .. 1000])
  print (sumAndCount [10, 20, 30])
  putStrLn (backwards "abc")
