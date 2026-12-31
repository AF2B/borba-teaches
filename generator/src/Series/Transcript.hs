-- | Runs the examples of an episode in the real tools and keeps the answers.
module Series.Transcript
  ( Language (..)
  , Answer (..)
  , answers
  , output
  )
where

import Data.Aeson (FromJSON (..), withObject, (.:))
import Data.Aeson qualified as Aeson
import Data.ByteString.Lazy qualified as LazyBytes
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Encoding qualified as Encoding
import Data.Text.IO qualified as TextIO
import Series.Lesson (Command (..))
import System.FilePath ((</>))
import System.IO (hClose, hSetEncoding, utf8)
import System.Process qualified as Process
import System.Timeout (timeout)

-- | The language of an episode.
data Language = Haskell | Lean
  deriving stock (Eq, Show, Enum, Bounded)

-- | A command and what the tool printed.
data Answer = Answer
  { command :: Command
  , printed :: Text
  }
  deriving stock (Eq, Show)

-- | An endless example must not stop the build forever.
limitMicroseconds :: Int
limitMicroseconds = 120_000_000

-- | Runs the commands in order, in one session that has the episode loaded. An
-- answer that fails without being expected to, or the opposite, is an error.
answers
  :: Language
  -> FilePath
  -- ^ the folder of the episode, where the commands run
  -> FilePath
  -- ^ the name of its source file
  -> [Command]
  -> IO (Either Text [Answer])
answers _ _ _ [] = pure (Right [])
answers language folder file commands = do
  printed <- case language of
    Haskell -> askGhci folder file commands
    Lean -> askLean folder file commands
  pure (zipWithExact commands =<< printed)

zipWithExact :: [Command] -> [(Bool, Text)] -> Either Text [Answer]
zipWithExact commands results
  | length commands /= length results =
      Left ("expected " <> Text.show (length commands) <> " answers, got " <> Text.show (length results))
  | otherwise = traverse check (zip commands results)
 where
  check (command, (failed, printed))
    | failed /= command.mustFail = Left ("unexpected result of '" <> command.input <> "':\n" <> printed)
    | otherwise = Right Answer{command, printed}

-- | Runs a whole episode, as a reader would, and returns what it prints.
output :: Language -> FilePath -> FilePath -> IO (Either Text Text)
output language folder file = case language of
  Haskell -> finished <$> run folder "runghc" [file] ""
  Lean -> do
    printed <- run folder "lean" ["--json", "-DwarningAsError=true", file] ""
    pure (Text.intercalate "\n" . map (.content) <$> (rejectErrors =<< messages =<< finished printed))
 where
  rejectErrors found = case [message.content | message <- found, message.severity == "error"] of
    [] -> Right found
    text : _ -> Left text

finished :: Maybe Text -> Either Text Text
finished = maybe (Left "took too long") (Right . Text.stripEnd)

run :: FilePath -> FilePath -> [String] -> Text -> IO (Maybe Text)
run folder program arguments typed = timeout limitMicroseconds $ do
  (readEnd, writeEnd) <- Process.createPipe
  hSetEncoding readEnd utf8
  let process =
        (Process.proc program arguments)
          { Process.cwd = Just folder
          , Process.std_in = Process.CreatePipe
          , Process.std_out = Process.UseHandle writeEnd
          , Process.std_err = Process.UseHandle writeEnd
          }
  Process.withCreateProcess process $ \input _ _ handle -> do
    mapM_ (\pipe -> hSetEncoding pipe utf8 >> TextIO.hPutStr pipe typed >> hClose pipe) input
    printed <- TextIO.hGetContents readEnd
    _ <- Process.waitForProcess handle
    pure printed

-- Haskell ---------------------------------------------------------------

marker :: Text
marker = "@@next@@"

askGhci :: FilePath -> FilePath -> [Command] -> IO (Either Text [(Bool, Text)])
askGhci folder file commands = do
  printed <-
    run folder "ghci" ["-v0", "-ignore-dot-ghci", "-fprint-error-index-links=never", file] typed
  pure
    ( map judge . take (length commands) . drop 1 . Text.splitOn (marker <> "\n") . (<> "\n")
        <$> finished printed
    )
 where
  typed =
    Text.unlines
      ( ":set prompt \"\""
          : ":set prompt-cont \"\""
          : say
          : concatMap (\one -> [wrap one.input, say]) commands
      )
  say = "System.IO.putStrLn \"" <> marker <> "\""
  wrap input
    | Text.elem '\n' input = ":{\n" <> input <> "\n:}"
    | otherwise = input
  judge text =
    ( any (`Text.isInfixOf` text) ["error:", "*** Exception"]
    , Text.dropWhileEnd (== '\n') (Text.dropWhile (== '\n') text)
    )

-- Lean ------------------------------------------------------------------

data Message = Message
  { line :: Int
  , severity :: Text
  , content :: Text
  }

instance FromJSON Message where
  parseJSON = withObject "message" $ \object -> do
    position <- object .: "pos"
    Message <$> position .: "line" <*> object .: "severity" <*> (Text.stripEnd <$> object .: "data")

messages :: Text -> Either Text [Message]
messages = traverse decode . Text.lines
 where
  decode text =
    either
      (const (Left text))
      Right
      (Aeson.eitherDecode (LazyBytes.fromStrict (Encoding.encodeUtf8 text)))

-- | Puts the commands after the episode in one file and tells the answers apart
-- by their line numbers.
askLean :: FilePath -> FilePath -> [Command] -> IO (Either Text [(Bool, Text)])
askLean folder file commands = do
  source <- TextIO.readFile (folder </> file)
  let starts = scanl (+) (length (Text.lines source) + 1) (map (length . Text.lines . (.input)) commands)
      ranges = zip starts (drop 1 starts)
  printed <-
    run folder "lean" ["--json", "--stdin"] (Text.unlines (Text.lines source <> map (.input) commands))
  pure $ do
    found <- messages =<< finished printed
    pure (map (answer found) ranges)
 where
  answer found (start, end) =
    let mine = [message | message <- found, message.line >= start, message.line < end]
     in (any ((== "error") . (.severity)) mine, Text.intercalate "\n" (map (.content) mine))
