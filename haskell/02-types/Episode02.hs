-- | Episode 02: types.
module Main (main) where

-- | A whole number that fits in the machine: 64 bits here.
quantity :: Int
quantity = 3

-- | A whole number without a limit.
stars :: Integer
stars = 2 ^ (100 :: Int)

-- | A number with a fraction, kept as an approximation.
weight :: Double
weight = 1.5

-- | True or false, and nothing else.
isPaid :: Bool
isPaid = True

-- | One character, in single quotes.
grade :: Char
grade = 'A'

-- | A text, in double quotes.
city :: String
city = "Recife"

-- | The type says what goes in and what comes out.
isLarge :: Int -> Bool
isLarge n = n > 100

main :: IO ()
main = do
  print quantity
  print stars
  print weight
  print isPaid
  print grade
  putStrLn city
  print (isLarge 250)
