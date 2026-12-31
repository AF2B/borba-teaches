{-# LANGUAGE OverloadedStrings #-}

-- | Episode 06: characters and text.
module Main (main) where

import Data.Char (isDigit, toUpper)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as TextIO

-- | A String is a list of characters, so list functions work on it.
shout :: String -> String
shout words' = map toUpper words' ++ "!"

-- | Text is the type for real data: compact and fast.
slug :: Text -> Text
slug title = Text.intercalate "-" (Text.words (Text.toLower title))

-- | True when every character is a digit, and there is at least one.
isCode :: Text -> Bool
isCode code = not (Text.null code) && Text.all isDigit code

-- | show turns a value into a String; Text.show turns it into Text.
summary :: Int -> Text
summary count = Text.show count <> " orders"

main :: IO ()
main = do
  putStrLn (shout "hello")
  TextIO.putStrLn (slug "  Strong Black Coffee ")
  print (isCode "00123", isCode "12a")
  TextIO.putStrLn (summary 3)
