-- | The text of an episode: a small subset of Markdown with blocks for drawings
-- and for code that runs.
module Series.Lesson
  ( Lesson (..)
  , Block (..)
  , Command (..)
  , Way (..)
  , parse
  , scenes
  )
where

import Control.Monad (when)
import Data.Text (Text)
import Data.Text qualified as Text
import Series.Scene (Scene)
import Series.Scene qualified as Scene

-- | An episode. The parameter is what each command carries: only its text at
-- first, and its answer after it runs.
data Lesson answer = Lesson
  { title :: Text
  , topic :: Text
  , lede :: Text
  , blocks :: [Block answer]
  }
  deriving stock (Eq, Show, Functor, Foldable, Traversable)

-- | One piece of the page.
data Block answer
  = Heading Text
  | Subheading Text
  | Paragraph Text
  | Drawing Scene
  | -- | names of declarations of the source file
    Code [Text]
  | -- | another file of the episode, whole
    File Text
  | Run [answer]
  | -- | a line of code and how to read it
    Reading [(Text, Text)]
  | Ways [Way answer]
  | Columns [Block answer] [Block answer]
  deriving stock (Eq, Show, Functor, Foldable, Traversable)

-- | One way of doing something: a declaration and a command that uses it.
data Way answer = Way
  { name :: Text
  , usage :: Text
  , declaration :: Maybe Text
  , example :: Maybe answer
  }
  deriving stock (Eq, Show, Functor, Foldable, Traversable)

-- | Something to type in the interpreter, and whether it must fail.
data Command = Command
  { input :: Text
  , mustFail :: Bool
  }
  deriving stock (Eq, Show)

-- | Every drawing of an episode.
scenes :: Lesson answer -> [Scene]
scenes lesson = concatMap inBlock lesson.blocks
 where
  inBlock block = case block of
    Drawing scene -> [scene]
    Columns left right -> concatMap inBlock (left <> right)
    Heading _ -> []
    Subheading _ -> []
    Paragraph _ -> []
    Code _ -> []
    File _ -> []
    Run _ -> []
    Reading _ -> []
    Ways _ -> []

-- | Reads the text of an episode.
parse :: Text -> Either Text (Lesson Command)
parse text = case filter (not . Text.null) (take 3 (Text.lines text)) of
  [titleLine, topicLine, ledeLine]
    | Just title <- Text.stripPrefix "# " titleLine
    , Just topic <- Text.stripPrefix "topic: " topicLine
    , Just lede <- Text.stripPrefix "> " ledeLine ->
        Lesson title topic lede <$> blocksOf (drop 3 (Text.lines text))
  _ -> Left "an episode starts with '# title', 'topic: ...' and '> summary'"

blocksOf :: [Text] -> Either Text [Block Command]
blocksOf [] = Right []
blocksOf (line : rest)
  | Text.null (Text.strip line) = blocksOf rest
  | Just heading <- Text.stripPrefix "## " line = (Heading heading :) <$> blocksOf rest
  | Just heading <- Text.stripPrefix "### " line = (Subheading heading :) <$> blocksOf rest
  | line == "<<<" = do
      let (left, afterLeft) = break (== "---") rest
          (right, afterRight) = break (== ">>>") (drop 1 afterLeft)
      block <- Columns <$> blocksOf left <*> blocksOf right
      (block :) <$> blocksOf (drop 1 afterRight)
  | Just header <- Text.stripPrefix ":::" line = do
      let (body, after) = break (== ":::") rest
      when (null after) (Left ("block without an end: " <> header))
      block <- special header body
      (block :) <$> blocksOf (drop 1 after)
  | otherwise = (Paragraph line :) <$> blocksOf rest

special :: Text -> [Text] -> Either Text (Block Command)
special header body = case kind of
  "scene" -> Drawing <$> Scene.parse argument body
  "code" -> Right (Code (map Text.strip (Text.splitOn ";" argument)))
  "file" -> Right (File argument)
  "run" -> Right (Run (commands body))
  "read" -> Reading <$> traverse reading filled
  "ways" -> Ways <$> traverse way filled
  _ -> Left ("unknown block: " <> header)
 where
  (kind, argument) = Text.strip <$> Text.breakOn " " header
  filled = filter (not . Text.null . Text.strip) body

fields :: Text -> [Text]
fields = map Text.strip . Text.splitOn " | "

reading :: Text -> Either Text (Text, Text)
reading line = case fields line of
  [code, meaning] -> Right (code, meaning)
  _ -> Left ("expected 'code | meaning': " <> line)

way :: Text -> Either Text (Way Command)
way line = case fields line of
  [name, usage] -> Right (Way name usage Nothing Nothing)
  [name, usage, declaration] -> Right (Way name usage (Just declaration) Nothing)
  [name, usage, "-", example] -> Right (Way name usage Nothing (Just (command example)))
  [name, usage, declaration, example] -> Right (Way name usage (Just declaration) (Just (command example)))
  _ -> Left ("expected 'name | use | declaration | example': " <> line)

-- | A line that starts with a space or a bar continues the command above it.
commands :: [Text] -> [Command]
commands [] = []
commands (line : rest)
  | Text.null (Text.strip line) = commands rest
  | otherwise = command (Text.intercalate "\n" (line : more)) : commands others
 where
  (more, others) = span continues rest
  continues next = any (`Text.isPrefixOf` next) [" ", "|"]

command :: Text -> Command
command text = case Text.stripPrefix "!" text of
  Just input -> Command{input, mustFail = True}
  Nothing -> Command{input = text, mustFail = False}
