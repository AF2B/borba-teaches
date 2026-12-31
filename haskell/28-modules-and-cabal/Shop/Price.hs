-- | Prices, always with two decimal places.
module Shop.Price
  ( Price
  , parse
  , render
  )
where

import Data.Char (isDigit)

-- | An amount in cents, never negative. The constructor is not exported, so
-- every price in the program came from this module.
newtype Price = Price Integer
  deriving (Show, Eq, Ord)

instance Semigroup Price where
  Price one <> Price other = Price (one + other)

instance Monoid Price where
  mempty = Price 0

-- | Longer texts are refused, because reading digits costs more than linear time.
maximumLength :: Int
maximumLength = 20

-- | Reads a price such as @12.50@.
parse
  :: String
  -- ^ digits, a dot and exactly two digits
  -> Maybe Price
  -- ^ nothing for any other form
parse text
  | length (take (maximumLength + 1) text) > maximumLength = Nothing
  | otherwise = case span isDigit text of
      (whole@(_ : _), ['.', tens, units])
        | isDigit tens && isDigit units -> Just (Price (digits (whole ++ [tens, units])))
      _ -> Nothing

-- | Writes a price in the form that 'parse' reads.
render :: Price -> String
render (Price cents) = show whole ++ "." ++ (if rest < 10 then "0" else "") ++ show rest
 where
  (whole, rest) = cents `divMod` 100

digits :: String -> Integer
digits = foldl' (\number digit -> number * 10 + toInteger (fromEnum digit - fromEnum '0')) 0
