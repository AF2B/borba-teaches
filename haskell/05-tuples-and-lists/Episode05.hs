-- | Episode 05: tuples and lists.
module Main (main) where

-- | A tuple: a fixed number of values, each with its own type.
item :: (String, Int)
item = ("coffee", 1250)

-- | A list: any number of values, all with the same type.
prices :: [Int]
prices = [1250, 300, 990]

-- | Adds one value at the front.
withDelivery :: [Int] -> [Int]
withDelivery values = 500 : values

-- | The first of a pair and the second of a pair.
label :: String
label = fst item ++ " costs " ++ show (snd item)

main :: IO ()
main = do
  print item
  print (withDelivery prices)
  print (length prices, sum prices, maximum prices)
  print (reverse prices)
  putStrLn label
