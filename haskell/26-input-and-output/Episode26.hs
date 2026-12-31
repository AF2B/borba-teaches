-- | Episode 26: input and output.
module Main (main) where

import Control.Exception (IOException, try)

-- | The rule is pure: text in, text out. It needs no file to be tested.
report :: String -> String
report content = "lines: " ++ show (length (lines content)) ++ ", words: " ++ show (length (words content))

-- | Reads a file. The failure becomes a value at the border of the program.
readSafely :: FilePath -> IO (Either IOException String)
readSafely path = try (readFile path)

-- | An action built from smaller actions.
showReport :: FilePath -> IO ()
showReport path = do
  result <- readSafely path
  case result of
    Left _ -> putStrLn (path ++ ": could not be read")
    Right content -> do
      let summary = report content
      putStrLn (path ++ ": " ++ summary)

main :: IO ()
main = mapM_ showReport ["orders.txt", "missing.txt"]
