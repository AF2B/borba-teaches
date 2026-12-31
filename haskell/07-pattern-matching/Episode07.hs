-- | Episode 07: pattern matching.
module Main (main) where

-- | One equation for each shape of a list.
summary :: [String] -> String
summary [] = "nothing"
summary [only] = only
summary [one, other] = one ++ " and " ++ other
summary (first : rest) = first ++ " and " ++ show (length rest) ++ " more"

-- | Takes a pair apart in the parameter.
lineTotal :: (Int, Int) -> Int
lineTotal (price, quantity) = price * quantity

-- | A name for the whole and names for the parts.
echoFirst :: String -> String
echoFirst "" = ""
echoFirst whole@(letter : _) = letter : whole

-- | A shape and a condition together.
sign :: (Int, String) -> String
sign (0, name) = name ++ ": zero"
sign (n, name)
  | n > 0 = name ++ ": positive"
  | otherwise = name ++ ": negative"

main :: IO ()
main = do
  mapM_ (putStrLn . summary) [[], ["ana"], ["ana", "bia"], ["ana", "bia", "caio"]]
  print (lineTotal (300, 4))
  putStrLn (echoFirst "hey")
  putStrLn (sign (-2, "balance"))
