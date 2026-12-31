-- | Episode 22: type classes.
module Main (main) where

-- | Types that can be shown to a customer.
class Display a where
  display :: a -> String

  -- | A default, that an instance may replace.
  displayAll :: [a] -> String
  displayAll values = unwords (map display values)

newtype Cents = Cents Integer
  deriving (Eq, Ord, Show)

data Size = Small | Large
  deriving (Eq, Ord, Show, Enum, Bounded)

instance Display Cents where
  display (Cents amount) = show (amount `div` 100) ++ "." ++ twoDigits (amount `mod` 100)
   where
    twoDigits rest = (if rest < 10 then "0" else "") ++ show rest

instance Display Size where
  display size = case size of
    Small -> "S"
    Large -> "L"

-- | A pair can be displayed when both parts can.
instance (Display a, Display b) => Display (a, b) where
  display (one, other) = display one ++ " " ++ display other

-- | Needs only an order, so it works for any type that has one.
biggest :: (Ord a) => a -> [a] -> a
biggest = foldl' max

main :: IO ()
main = do
  putStrLn (display (Cents 1250))
  putStrLn (displayAll [Small, Large])
  putStrLn (display (Large, Cents 305))
  print (biggest (Cents 0) [Cents 300, Cents 1250])
