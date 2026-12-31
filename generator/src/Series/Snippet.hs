-- | Pieces of the source file of an episode, so that a page never shows code that
-- was not compiled.
module Series.Snippet
  ( find
  )
where

import Data.List qualified as List
import Data.Text (Text)
import Data.Text qualified as Text

-- | Finds a declaration by its name and leaves its comment out. A declaration
-- ends at the first blank line.
find
  :: Text
  -- ^ the whole source file
  -> Text
  -- ^ the name, or the start of the line that defines it
  -> Either Text Text
find source name = case List.find (any defines) paragraphs of
  Just paragraph -> Right (Text.intercalate "\n" paragraph)
  Nothing -> Left ("no declaration called " <> name)
 where
  paragraphs = map (withoutComment . Text.lines) (Text.splitOn "\n\n" source)
  defines line = any (\keyword -> startsWith (keyword <> name) line) keywords

startsWith :: Text -> Text -> Bool
startsWith prefix line = case Text.stripPrefix prefix line of
  Just rest -> Text.null rest || Text.take 1 rest `elem` [" ", ",", "."]
  Nothing -> False

keywords :: [Text]
keywords =
  [ ""
  , "data "
  , "newtype "
  , "type "
  , "class "
  , "def "
  , "partial def "
  , "theorem "
  , "structure "
  , "inductive "
  , "abbrev "
  , "instance "
  , "@[simp] theorem "
  ]

withoutComment :: [Text] -> [Text]
withoutComment paragraph = case dropWhile Text.null paragraph of
  line : rest
    | "/-" `Text.isPrefixOf` line -> drop 1 (dropWhile (not . Text.isSuffixOf "-/") (line : rest))
    | "--" `Text.isPrefixOf` line -> dropWhile ("--" `Text.isPrefixOf`) rest
  other -> other
