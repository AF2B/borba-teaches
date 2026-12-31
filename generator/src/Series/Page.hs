-- | Turns the episodes into one HTML page.
module Series.Page
  ( Episode (..)
  , Assets (..)
  , site
  , inline
  )
where

import Data.Aeson ((.=))
import Data.Aeson qualified as Aeson
import Data.Aeson.Text qualified as Aeson
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Lazy qualified as LazyText
import Series.Lesson (Block (..), Command (..), Lesson (..), Way (..))
import Series.Scene
  ( Action (..)
  , Change (..)
  , Form (..)
  , Point (..)
  , Scene (..)
  , Shape (..)
  , Step (..)
  , Tone (..)
  , sceneWidth
  )
import Series.Snippet qualified as Snippet
import Series.Transcript (Answer (..), Language (..))

-- | An episode that is ready to show: its examples already ran.
data Episode = Episode
  { language :: Language
  , number :: Int
  , fileName :: Text
  , source :: Text
  , files :: Map Text Text
  -- ^ the other files of the episode, by path
  , printed :: Text
  , lesson :: Lesson Answer
  }

-- | The fixed files of the site. @shell@ has a mark such as @{{style}}@ where each
-- other part goes.
data Assets = Assets
  { shell :: Text
  , style :: Text
  , player :: Text
  , roadmap :: Text
  }

-- | The whole site, as one document that needs no other file.
site :: Assets -> [Episode] -> Either Text Text
site assets episodes = do
  pages <- traverse (page episodes) episodes
  pure (foldr fill assets.shell (parts pages))
 where
  fill (mark, content) = Text.replace ("{{" <> mark <> "}}") content
  listOf wanted = Text.concat [entry episode | episode <- episodes, episode.language == wanted]
  parts pages =
    [ ("style", assets.style)
    , ("player", assets.player)
    , ("roadmap", assets.roadmap)
    , ("haskell", listOf Haskell)
    , ("lean", listOf Lean)
    , ("episodes", Text.concat pages)
    ]

entry :: Episode -> Text
entry episode =
  "<li><a href=\"#"
    <> anchor episode
    <> "\"><span>"
    <> twoDigits episode.number
    <> "</span><strong>"
    <> escape episode.lesson.topic
    <> "</strong>"
    <> inline episode.lesson.title
    <> "</a></li>\n"

anchor :: Episode -> Text
anchor episode = Text.toLower (Text.show episode.language) <> "-" <> twoDigits episode.number

twoDigits :: Int -> Text
twoDigits = Text.justifyRight 2 '0' . Text.show

page :: [Episode] -> Episode -> Either Text Text
page episodes episode = do
  sections <- traverse (block episode) episode.lesson.blocks
  pure $
    Text.concat
      [ "<template id=\"" <> anchor episode <> "\" data-title=\"" <> escape episode.lesson.topic <> "\">\n"
      , "<section class=\"band\"><div class=\"in\">\n"
      , "<p class=\"where\"><a href=\"#"
          <> Text.toLower language
          <> "\">"
          <> language
          <> " do zero</a>, EP "
          <> twoDigits episode.number
          <> ": "
          <> escape episode.lesson.topic
          <> "</p>\n"
      , "<h1>" <> inline episode.lesson.title <> "</h1>\n"
      , "<p class=\"lede\">" <> inline episode.lesson.lede <> "</p>\n"
      , Text.concat sections
      , "</div></section>\n"
      , wholeFile episode
      , neighbours episodes episode
      , "</template>\n"
      ]
 where
  language = Text.show episode.language

wholeFile :: Episode -> Text
wholeFile episode =
  Text.concat
    [ "<section class=\"band\"><div class=\"in\">\n"
    , "<div class=\"bar\"><h2>O episódio inteiro num arquivo</h2><button class=\"copy\" type=\"button\">Copiar código</button></div>\n"
    , "<p>Salve como <code>"
        <> episode.fileName
        <> "</code> e rode com <code>"
        <> command
        <> " "
        <> episode.fileName
        <> "</code>.</p>\n"
    , "<pre class=\"source\">"
        <> Text.intercalate "\n" (map line (Text.lines (Text.strip episode.source)))
        <> "</pre>\n"
    , if Text.null episode.printed
        then "<p class=\"soft\">O arquivo não imprime nada: o Lean conferiu tudo e não achou erro.</p>\n"
        else "<h3 class=\"after\">Saída</h3>\n<pre><b>" <> escape episode.printed <> "</b></pre>\n"
    , "</div></section>\n"
    ]
 where
  command = case episode.language of
    Haskell -> "runghc"
    Lean -> "lean"
  line text
    | any (`Text.isPrefixOf` Text.stripStart text) ["--", "/-"] = "<i>" <> escape text <> "</i>"
    | otherwise = escape text

neighbours :: [Episode] -> Episode -> Text
neighbours episodes episode =
  "<nav class=\"band next\"><div class=\"in\">"
    <> link "Anterior" (episode.number - 1)
    <> link "Próximo" (episode.number + 1)
    <> "</div></nav>\n"
 where
  link label wanted = case [other | other <- episodes, other.language == episode.language, other.number == wanted] of
    other : _ ->
      "<a href=\"#"
        <> anchor other
        <> "\"><span>"
        <> label
        <> "</span>"
        <> escape other.lesson.topic
        <> "</a>"
    [] ->
      "<a href=\"#roadmap\"><span>"
        <> (if wanted > episode.number then "Depois daqui" else "Começo")
        <> "</span>"
        <> (if wanted > episode.number then "Roadmap" else "Mapa da série")
        <> "</a>"

-- Blocks ------------------------------------------------------------------

block :: Episode -> Block Answer -> Either Text Text
block episode part = case part of
  Heading text -> Right ("<h2>" <> inline text <> "</h2>\n")
  Subheading text -> Right ("<h3>" <> inline text <> "</h3>\n")
  Paragraph text -> Right ("<p>" <> inline text <> "</p>\n")
  Drawing scene -> Right (drawing scene)
  Code names -> do
    found <- traverse declaration names
    Right ("<pre>" <> escape (Text.intercalate "\n\n" found) <> "</pre>\n")
  File path -> case Map.lookup path episode.files of
    Just content ->
      Right
        ("<h3><code>" <> escape path <> "</code></h3>\n<pre>" <> escape (Text.strip content) <> "</pre>\n")
    Nothing -> Left ("no file called " <> path)
  Run shown -> Right ("<pre>" <> Text.intercalate "\n" (map (answer episode.language) shown) <> "</pre>\n")
  Reading rows ->
    Right
      ( "<dl class=\"read\">"
          <> Text.concat
            [ "<div><dt>" <> escape code <> "</dt><dd>" <> inline meaning <> "</dd></div>"
            | (code, meaning) <- rows
            ]
          <> "</dl>\n"
      )
  Ways rows -> do
    shown <- traverse way rows
    Right ("<div class=\"forms\">" <> Text.concat shown <> "</div>\n")
  Columns left right -> do
    one <- traverse (block episode) left
    other <- traverse (block episode) right
    Right
      ( "<div class=\"pair\"><div>"
          <> Text.concat one
          <> "</div><div>"
          <> Text.concat other
          <> "</div></div>\n"
      )
 where
  declaration = Snippet.find episode.source
  way row = do
    code <- traverse declaration row.declaration
    let shown = maybe [] (pure . escape) code <> maybe [] (pure . answer episode.language) row.example
    Right
      ( "<div><div><h3>"
          <> inline row.name
          <> "</h3><p>"
          <> inline row.usage
          <> "</p></div><pre>"
          <> Text.intercalate "\n\n" shown
          <> "</pre></div>"
      )

-- | An error message can be long; the first lines say what is wrong.
errorLines :: Int
errorLines = 8

answer :: Language -> Answer -> Text
answer language shown = Text.intercalate "\n" (typed <> result)
 where
  inputLines = map escape (Text.lines shown.command.input)
  typed = case language of
    Haskell ->
      zipWith
        (\prompt text -> "<i>" <> prompt <> "</i> " <> text)
        ("ghci&gt;" : repeat "ghci|")
        inputLines
    Lean -> inputLines
  result
    | Text.null shown.printed = []
    | shown.command.mustFail =
        let printed = Text.lines shown.printed
            kept = take errorLines (takeWhile (not . Text.null . Text.strip) printed)
            rest = drop (length kept) printed
         in [ "<b class=\"no\">"
                <> escape (Text.intercalate "\n" kept)
                <> "</b>"
                <> (if null rest then "" else "\n<i>(o resto da mensagem foi cortado)</i>")
            ]
    | otherwise = ["<b>" <> escape shown.printed <> "</b>"]

-- Drawings ----------------------------------------------------------------

drawing :: Scene -> Text
drawing scene =
  Text.concat
    [ "<div class=\"lab"
        <> (if silent then " silent" else "")
        <> "\"><figure><div class=\"bar\"><h3>"
        <> inline scene.title
        <> "</h3><button class=\"toggle\" type=\"button\">Pausar</button></div>"
    , "<svg viewBox=\"0 0 "
        <> Text.show sceneWidth
        <> " "
        <> Text.show scene.height
        <> "\" role=\"img\" aria-label=\""
        <> escape description
        <> "\" data-steps=\""
        <> escape script
        <> "\">"
    , Text.concat
        [shapeMark shape | wanted <- [0 .. 5], shape <- scene.shapes, depth shape.form == (wanted :: Int)]
    , "</svg>"
    , maybe "" (\text -> "<figcaption>" <> inline text <> "</figcaption>") scene.caption
    , "</figure>"
    , if silent then "" else "<ol class=\"steps\">" <> Text.concat (map item scene.steps) <> "</ol>"
    , "</div>\n"
    ]
 where
  silent = all (Text.null . (.detail)) scene.steps
  description =
    Text.unwords
      ( plain scene.title
          : maybe [] (pure . plain) scene.caption
            <> [plain step.heading <> ": " <> plain step.detail | not silent, step <- scene.steps]
      )
  plain = Text.filter (`notElem` ['`', '*'])
  script = LazyText.toStrict (Aeson.encodeToLazyText (map stepValue scene.steps))
  item step =
    "<li><button type=\"button\"><strong>"
      <> inline step.heading
      <> "</strong>"
      <> inline step.detail
      <> "</button></li>"

stepValue :: Step -> Aeson.Value
stepValue step =
  Aeson.object
    [ "words" .= length (Text.words (step.heading <> " " <> step.detail))
    , "phases" .= [map actionValue step.first, map actionValue step.second]
    ]

actionValue :: Action -> Aeson.Value
actionValue action = Aeson.object ("on" .= action.target : change)
 where
  change = case action.change of
    Show -> ["show" .= True]
    Hide -> ["show" .= False]
    Write text -> ["text" .= text]
    Paint tone -> ["tone" .= toneName tone]
    MoveTo (Point x y) -> ["to" .= [x, y]]
    Follow pipe stays -> ["pipe" .= pipe, "stays" .= stays]
    Return pipe stays -> ["pipe" .= pipe, "stays" .= stays, "back" .= True]

toneName :: Tone -> Text
toneName = Text.toLower . Text.show

-- | Who is drawn first, and so stays behind.
depth :: Form -> Int
depth form = case form of
  Frame{} -> 0
  Pipe _ -> 1
  Arrow _ -> 2
  Cube{} -> 3
  Label{} -> 4
  Tag{} -> 5

shapeMark :: Shape -> Text
shapeMark shape =
  Text.concat
    [ "<g class=\""
    , kind
    , " "
    , toneName shape.tone
    , "\" data-id=\""
    , escape shape.name
    , "\""
    , if shape.visible then "" else " style=\"opacity:0\""
    , position
    , ">"
    , content
    , "</g>"
    ]
 where
  at (Point x y) =
    " data-x=\""
      <> Text.show x
      <> "\" data-y=\""
      <> Text.show y
      <> "\" transform=\"translate("
      <> Text.show x
      <> " "
      <> Text.show y
      <> ")\""
  (kind, position, content) = case shape.form of
    Cube point text label ->
      ( "cube"
      , at point
      , "<path class=\"up\" d=\"M0-60 55-32 0-4-55-32Z\"/><path class=\"near\" d=\"M-55-32 0-4V60L-55 32Z\"/><path class=\"far\" d=\"M55-32 0-4V60L55 32Z\"/>"
          <> "<g class=\"plate\"><rect y=\"-13\" height=\"34\"/><text y=\"4\">"
          <> escape text
          <> "</text></g>"
          <> maybe "" (\name -> "<text class=\"name\" y=\"86\">" <> escape name <> "</text>") label
      )
    Tag point text -> ("tag", at point, "<rect y=\"-17\" height=\"34\"/><text>" <> escape text <> "</text>")
    Label point text -> ("label", at point, "<text>" <> escape text <> "</text>")
    Frame point width height text ->
      ( "frame"
      , at point
      , "<rect width=\""
          <> Text.show width
          <> "\" height=\""
          <> Text.show height
          <> "\"/><text x=\"2\" y=\"-14\">"
          <> escape text
          <> "</text>"
      )
    Pipe points -> ("pipe", "", "<path d=\"" <> route points <> "\"/><path d=\"" <> route points <> "\"/>")
    Arrow points -> ("arrow", "", "<path d=\"" <> route points <> "\" marker-end=\"url(#tip)\"/>")
  route points = "M" <> Text.intercalate " " [Text.show x <> "," <> Text.show y | Point x y <- points]

-- Text --------------------------------------------------------------------

-- | Plain text to HTML, with @`code`@, @*emphasis*@ and @[links](address)@.
inline :: Text -> Text
inline text = Text.concat (zipWith piece [0 :: Int ..] (Text.splitOn "`" text))
 where
  piece index part
    | odd index = "<code>" <> escape part <> "</code>"
    | otherwise = links (Text.concat (zipWith emphasis [0 :: Int ..] (Text.splitOn "*" (escape part))))
  emphasis index part
    | odd index = "<em>" <> part <> "</em>"
    | otherwise = part
  links part = case Text.breakOn "](" part of
    (before, after)
      | not (Text.null after)
      , (start, label) <- Text.breakOnEnd "[" before
      , (address, rest) <- Text.breakOn ")" (Text.drop 2 after) ->
          Text.dropEnd 1 start
            <> "<a href=\""
            <> address
            <> "\">"
            <> label
            <> "</a>"
            <> links (Text.drop 1 rest)
    _ -> part

escape :: Text -> Text
escape =
  Text.replace "\"" "&quot;"
    . Text.replace ">" "&gt;"
    . Text.replace "<" "&lt;"
    . Text.replace "&" "&amp;"
