-- | Episode 25: applicatives and traverse.
module Main (main) where

data Problem = MissingName | BadPrice
  deriving (Show, Eq)

data Product = Product String Int
  deriving (Show, Eq)

-- | Like Either, but keeps every problem instead of only the first.
data Checked a
  = Failed [Problem]
  | Passed a
  deriving (Show, Eq)

instance Functor Checked where
  fmap _ (Failed problems) = Failed problems
  fmap change (Passed value) = Passed (change value)

instance Applicative Checked where
  pure = Passed
  Failed one <*> Failed other = Failed (one ++ other)
  Failed problems <*> Passed _ = Failed problems
  Passed change <*> checked = fmap change checked

checkName :: String -> Checked String
checkName name = if null name then Failed [MissingName] else Passed name

checkPrice :: Int -> Checked Int
checkPrice price = if price <= 0 then Failed [BadPrice] else Passed price

-- | Fills the constructor with two independent checks.
product' :: String -> Int -> Checked Product
product' name price = Product <$> checkName name <*> checkPrice price

main :: IO ()
main = do
  print (product' "tea" 300)
  print (product' "" 0)
  print (traverse checkPrice [300, 0, 500, -1])
  print ((+) <$> Just 2 <*> Just (3 :: Int))
