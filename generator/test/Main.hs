-- | Checks the parts of the generator that a wrong page would not reveal.
module Main (main) where

import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.IO qualified as TextIO
import Hedgehog (Gen, Property, assert, forAll, property, (===))
import Hedgehog.Gen qualified as Gen
import Hedgehog.Range qualified as Range
import Series.Lesson (Block (..), Command, Lesson (..))
import Series.Lesson qualified as Lesson
import Series.Page (Assets (..))
import Series.Page qualified as Page
import Series.Scene qualified as Scene
import Series.Snippet qualified as Snippet
import Test.Tasty (TestTree, defaultMain, testGroup)
import Test.Tasty.HUnit (Assertion, assertBool, assertFailure, testCase, (@?=))
import Test.Tasty.Hedgehog (testProperty)

main :: IO ()
main = defaultMain (testGroup "Series" [pageTests, sceneTests, lessonTests, snippetTests])

-- Page ------------------------------------------------------------------

-- | The mark of the author. It never depends on the title of the site.
logo :: Text
logo = "<a class=\"logo\" href=\"#home\" aria-label=\"BORBA, início\">BORBA<span>.</span></a>"

contacts :: [Text]
contacts =
  [ "https://github.com/AF2B"
  , "https://gitlab.com/andre.borbaaf2b"
  , "mailto:andre.borbaaf2b@gmail.com"
  ]

pageTests :: TestTree
pageTests =
  testGroup
    "Page"
    [ testCase "the logo comes first in the header, whatever the title is" $ do
        html <- emptySite (Text.replace "Haskell e Lean do zero" "Another title")
        assertBool "logo" (logo `Text.isPrefixOf` Text.strip (between "<header>" "</header>" html))
    , testCase "the footer has the three contacts" $ do
        html <- emptySite id
        let footer = between "<footer>" "</footer>" html
        mapM_ (\contact -> assertBool (Text.unpack contact) (contact `Text.isInfixOf` footer)) contacts
    , testCase "every mark of the shell is filled" $ do
        html <- emptySite id
        assertBool "a mark is left" (not ("{{" `Text.isInfixOf` html))
    , testProperty "text from a lesson never becomes a tag" noTagFromText
    ]

emptySite :: (Text -> Text) -> IO Text
emptySite change = do
  shell <- change <$> TextIO.readFile "../assets/shell.html"
  either
    (assertFailure . Text.unpack)
    pure
    (Page.site Assets{shell, style = "", player = "", roadmap = ""} [])

between :: Text -> Text -> Text -> Text
between start end = fst . Text.breakOn end . Text.drop (Text.length start) . snd . Text.breakOn start

noTagFromText :: Property
noTagFromText = property $ do
  text <- forAll (Gen.text (Range.linear 0 40) (Gen.element ("<>&\"ab " :: String)))
  assert (not (Text.any (`elem` ("<>" :: String)) (Page.inline text)))

-- Scene -----------------------------------------------------------------

sceneTests :: TestTree
sceneTests =
  testGroup
    "Scene"
    [ testCase
        "accepts elements that do not touch"
        (["tag a 80 60 one", "tag b 300 60 two", "step Start | Nothing."] `finds` [])
    , testCase
        "refuses two elements in the same place"
        (["tag a 80 60 one", "tag b 90 60 two"] `complains` "covers")
    , testCase
        "refuses an element outside the drawing"
        (["tag a 470 60 one"] `complains` "leaves the drawing")
    , testCase
        "refuses an arrow over an element"
        (["tag a 240 60 one", "arrow x 80,60 400,60"] `complains` "crosses")
    , testCase "sees what only happens in a later step" $
        ["tag a 80 60 one", "tag b 300 60 two", "step Move | It lands on the other.", "  a @ 300 60"]
          `complains` "covers"
    , testCase
        "refuses a name that does not exist"
        (["tag a 80 60 one", "step Show | Something.", "  show b"] `complains` "no element")
    , testCase
        "refuses a colour that does not exist"
        (["tag a 80 60 one :grey"] `complains` "unknown colour")
    , testProperty "reads the place of every element" readsPlaces
    ]

problemsOf :: [Text] -> Either Text [Text]
problemsOf body = Scene.problems <$> Scene.parse "200 Test" body

finds :: [Text] -> [Text] -> Assertion
finds body expected = problemsOf body @?= Right expected

complains :: [Text] -> Text -> Assertion
complains body expected = case problemsOf body of
  Right found -> assertBool (show found) (any (expected `Text.isInfixOf`) found)
  Left problem -> assertBool (Text.unpack problem) (expected `Text.isInfixOf` problem)

readsPlaces :: Property
readsPlaces = property $ do
  places <- forAll (Gen.list (Range.linear 1 10) ((,) <$> coordinate <*> coordinate))
  let line index (x, y) = Text.unwords ["tag", "t" <> Text.show index, Text.show x, Text.show y, "word"]
      body = zipWith line [1 :: Int ..] places
  fmap (map (.form) . (.shapes)) (Scene.parse "200 Test" body)
    === Right [Scene.Tag (Scene.Point x y) "word" | (x, y) <- places]
 where
  coordinate = Gen.int (Range.linear 0 480)

-- Lesson ----------------------------------------------------------------

lessonTests :: TestTree
lessonTests =
  testGroup
    "Lesson"
    [ testCase "refuses a block that is never closed" (refused ":::run\n1 + 1")
    , testCase "refuses a block that does not exist" (refused ":::table\na\n:::")
    , testProperty "reads back every row of a table" readsRows
    ]

lessonWith :: Text -> Either Text (Lesson Command)
lessonWith body = Lesson.parse ("# Title\ntopic: Topic\n> Summary\n\n" <> body)

refused :: Text -> Assertion
refused body = either (const (pure ())) (assertFailure . show) (lessonWith body)

readsRows :: Property
readsRows = property $ do
  rows <- forAll (Gen.list (Range.linear 1 8) ((,) <$> cell <*> cell))
  let body = Text.unlines ([":::read"] <> [code <> " | " <> meaning | (code, meaning) <- rows] <> [":::"])
  fmap (.blocks) (lessonWith body) === Right [Reading rows]

-- | Text with the symbols that code uses, a bar without spaces included.
cell :: Gen Text
cell = Text.cons <$> Gen.alpha <*> Gen.text (Range.linear 0 20) (Gen.element ("abc|()<-:=+*" :: String))

-- Snippet ---------------------------------------------------------------

snippetTests :: TestTree
snippetTests =
  testGroup
    "Snippet"
    [ testCase
        "leaves the comment out"
        (Snippet.find sample "double" @?= Right "double :: Int -> Int\ndouble n = n * 2")
    , testCase
        "does not mistake a longer name"
        (Snippet.find sample "doub" @?= Left "no declaration called doub")
    , testCase "finds a Lean theorem below its attribute" $
        Snippet.find "/-- Text. -/\n@[simp]\ntheorem one : 1 = 1 := rfl\n" "one"
          @?= Right "@[simp]\ntheorem one : 1 = 1 := rfl"
    ]

sample :: Text
sample = "-- | Two times.\ndouble :: Int -> Int\ndouble n = n * 2\n\nother :: Int\nother = 1"
