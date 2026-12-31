-- | Episode 14: composition.
module Main (main) where

import Data.Char (isAlpha, toLower)
import Data.Function ((&))

-- | Reads from right to left: keep the letters, then lower them, then compare.
isPalindrome :: String -> Bool
isPalindrome text = clean == reverse clean
 where
  clean = (map toLower . filter isAlpha) text

-- | A new function from three others, with no parameter in sight.
countLongWords :: String -> Int
countLongWords = length . filter ((> 4) . length) . words

-- | The same steps, from top to bottom.
countLongWords' :: String -> Int
countLongWords' text =
  text
    & words
    & filter (\word -> length word > 4)
    & length

main :: IO ()
main = do
  print (isPalindrome "Never odd or even")
  print (countLongWords "strong black coffee now")
  print (countLongWords' "strong black coffee now")
  print $ sum $ map length ["ab", "c"]
