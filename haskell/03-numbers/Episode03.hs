-- | Episode 03: numbers and operators.
module Main (main) where

-- | How many full boxes the items fill.
fullBoxes :: Int -> Int
fullBoxes items = items `div` boxSize

-- | How many items stay out of the full boxes.
leftover :: Int -> Int
leftover items = items `mod` boxSize

boxSize :: Int
boxSize = 6

-- | The mean needs a fraction, so the whole numbers are converted first.
average :: Int -> Int -> Double
average total count = fromIntegral total / fromIntegral count

-- | Rounds to the nearest whole number.
rounded :: Double -> Int
rounded = round

main :: IO ()
main = do
  print (fullBoxes 20)
  print (leftover 20)
  print (average 7 2)
  print (map rounded [0.5, 1.5, 2.5])
