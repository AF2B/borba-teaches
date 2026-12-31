-- | Builds the site: reads the episodes, runs their examples, checks the drawings
-- and writes one HTML file. With folders as arguments, it only checks those.
module Main (main) where

import Control.Concurrent.Async (forConcurrently)
import Control.Concurrent.QSem (newQSem, signalQSem, waitQSem)
import Control.Exception (bracket_)
import Control.Monad (unless)
import Data.Either (partitionEithers)
import Data.Foldable (toList)
import Data.List (isSuffixOf, mapAccumL, sort)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as TextIO
import Data.Text.Read qualified as Read
import Series.Lesson (Lesson)
import Series.Lesson qualified as Lesson
import Series.Page (Assets (..), Episode (..))
import Series.Page qualified as Page
import Series.Scene qualified as Scene
import Series.Transcript (Answer, Language (..))
import Series.Transcript qualified as Transcript
import System.Directory (createDirectoryIfMissing, doesDirectoryExist, doesFileExist, listDirectory)
import System.Environment (getArgs)
import System.Exit (exitFailure, exitSuccess)
import System.FilePath ((</>))
import System.IO (stderr)

-- | Each episode starts a compiler, which uses about half a gigabyte.
compilersAtOnce :: Int
compilersAtOnce = 6

main :: IO ()
main = do
  wanted <- getArgs
  every <- concat <$> traverse episodeFolders [minBound .. maxBound]
  let folders = if null wanted then every else filter ((`elem` wanted) . snd) every
  slots <- newQSem compilersAtOnce
  results <- forConcurrently folders $ \(language, folder) ->
    bracket_ (waitQSem slots) (signalQSem slots) (labelled folder <$> readEpisode language folder)
  let (failures, episodes) = partitionEithers results
  unless (null failures) (stop failures)
  unless (null wanted) exitSuccess
  assets <-
    Assets
      <$> TextIO.readFile "assets/shell.html"
      <*> TextIO.readFile "assets/style.css"
      <*> TextIO.readFile "assets/player.js"
      <*> TextIO.readFile "assets/roadmap.html"
  case Page.site assets episodes of
    Left problem -> stop [problem]
    Right html -> do
      createDirectoryIfMissing True "site"
      TextIO.writeFile "site/index.html" html
      TextIO.putStrLn
        (Text.show (length episodes) <> " episodes, " <> Text.show (Text.length html `div` 1000) <> " kB")
 where
  labelled folder = either (\problem -> Left (Text.pack folder <> ": " <> problem)) Right
  stop failures = mapM_ (TextIO.hPutStrLn stderr) failures >> exitFailure

episodeFolders :: Language -> IO [(Language, FilePath)]
episodeFolders language = do
  let root = case language of
        Haskell -> "haskell"
        Lean -> "lean"
  names <- sort <$> listDirectory root
  pure [(language, root </> name) | name <- names]

readEpisode :: Language -> FilePath -> IO (Either Text Episode)
readEpisode language folder = do
  let extension = case language of
        Haskell -> ".hs"
        Lean -> ".lean"
  files <- filter (extension `isSuffixOf`) <$> listDirectory folder
  hasLesson <- doesFileExist (folder </> "lesson.md")
  case (files, numberOf folder) of
    ([file], Right number) | hasLesson -> do
      source <- TextIO.readFile (folder </> file)
      parsed <- Lesson.parse <$> TextIO.readFile (folder </> "lesson.md")
      case parsed >>= accepted of
        Left problem -> pure (Left problem)
        Right lesson -> do
          answered <- Transcript.answers language folder file (toList lesson)
          printed <- Transcript.output language folder file
          others <- otherFiles folder
          pure $ do
            found <- answered
            shown <- printed
            Right
              Episode
                { language
                , number
                , fileName = Text.pack file
                , source
                , files = others
                , printed = shown
                , lesson = fill found lesson
                }
    _ -> pure (Left "expected a number, one source file and lesson.md")
 where
  accepted lesson = case concatMap Scene.problems (Lesson.scenes lesson) of
    [] -> Right lesson
    problems -> Left (Text.intercalate "\n  " problems)

-- | Everything below the folder of an episode, by path.
otherFiles :: FilePath -> IO (Map Text Text)
otherFiles folder = Map.fromList <$> (listDirectory folder >>= fmap concat . traverse (visit ""))
 where
  visit parent name = do
    let path = parent </> name
    isFolder <- doesDirectoryExist (folder </> path)
    if isFolder
      then listDirectory (folder </> path) >>= fmap concat . traverse (visit path)
      else (\content -> [(Text.pack path, content)]) <$> TextIO.readFile (folder </> path)

numberOf :: FilePath -> Either String Int
numberOf folder = fst <$> Read.decimal (Text.takeWhileEnd (/= '/') (Text.pack folder))

-- | Puts the answers in the places of the commands, in the same order.
fill :: [Answer] -> Lesson command -> Lesson Answer
fill found lesson = fromMaybe lesson{Lesson.blocks = []} (sequenceA (snd (mapAccumL next found lesson)))
 where
  next remaining _ = case remaining of
    answer : rest -> (rest, Just answer)
    [] -> ([], Nothing)
