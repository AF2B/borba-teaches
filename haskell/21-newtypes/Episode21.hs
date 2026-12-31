-- | Episode 21: newtypes and closed constructors.
module Main (main) where

-- | An amount of money in cents. It never mixes with other numbers.
newtype Cents = Cents Integer
  deriving (Show, Eq, Ord)

-- | A percentage from 0 to 100, always.
newtype Percent = Percent Integer
  deriving (Show, Eq, Ord)

-- | The only door: a value outside the range never becomes a Percent.
percent :: Integer -> Maybe Percent
percent value
  | value >= 0 && value <= 100 = Just (Percent value)
  | otherwise = Nothing

add :: Cents -> Cents -> Cents
add (Cents one) (Cents other) = Cents (one + other)

-- | The discount rounds down, and what is left comes by subtraction, so the two
-- parts always add up to the price.
split :: Percent -> Cents -> (Cents, Cents)
split (Percent rate) (Cents price) = (Cents discount, Cents (price - discount))
 where
  discount = price * rate `div` 100

-- | Only a new name for the same type: it protects nothing.
type Name = String

greet :: Name -> String
greet name = "hello, " ++ name

main :: IO ()
main = do
  print (add (Cents 1250) (Cents 300))
  print (percent 10, percent 130)
  print (fmap (\rate -> split rate (Cents 999)) (percent 10))
  putStrLn (greet "Ana")
