-- | Episode 04: decisions.
module Main (main) where

-- | The shipping price in cents, with an if.
shipping :: Int -> Int
shipping total = if total >= 10000 then 0 else 1500

-- | The same idea with more than two answers: guards.
discountPercent :: Int -> Int
discountPercent total
  | total >= 50000 = 15
  | total >= 20000 = 10
  | total >= 10000 = 5
  | otherwise = 0

-- | A case compares one value with several shapes.
dayName :: Int -> String
dayName day = case day of
  6 -> "saturday"
  7 -> "sunday"
  _ -> "weekday"

-- | An if is a value, so it fits inside another expression.
receipt :: Int -> String
receipt total = "shipping: " ++ (if shipping total == 0 then "free" else "paid")

main :: IO ()
main = do
  print (shipping 12000)
  print (map discountPercent [60000, 25000, 100])
  putStrLn (dayName 7)
  putStrLn (receipt 5000)
