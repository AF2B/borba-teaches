-- | Animated drawings: their text form, and the checks that keep them readable.
--
-- A scene has shapes and steps. Each step has two phases: first the plain
-- actions, then the ones marked with a dot.
module Series.Scene
  ( Scene (..)
  , Shape (..)
  , Form (..)
  , Tone (..)
  , Point (..)
  , Step (..)
  , Action (..)
  , Change (..)
  , sceneWidth
  , parse
  , problems
  )
where

import Data.Char (isAsciiLower)
import Data.List (tails)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Maybe (fromMaybe, isNothing, listToMaybe)
import Data.Text (Text)
import Data.Text qualified as Text
import Data.Text.Read qualified as Read

-- | A whole drawing.
data Scene = Scene
  { title :: Text
  , height :: Int
  , caption :: Maybe Text
  , shapes :: [Shape]
  , steps :: [Step]
  }
  deriving stock (Eq, Show)

-- | One named element of a drawing.
data Shape = Shape
  { name :: Text
  , visible :: Bool
  , tone :: Tone
  , form :: Form
  }
  deriving stock (Eq, Show)

-- | What an element looks like. Positions are the centre, except for a frame,
-- which uses its top left corner.
data Form
  = -- | plate text, and the label below
    Cube Point Text (Maybe Text)
  | Tag Point Text
  | Label Point Text
  | -- | corner, width, height and title
    Frame Point Int Int Text
  | Pipe [Point]
  | Arrow [Point]
  deriving stock (Eq, Show)

-- | A place in the drawing.
data Point = Point Int Int
  deriving stock (Eq, Show)

-- | The meaning that a colour carries.
data Tone = White | Dark | Blue | Red | Ghost | Green
  deriving stock (Eq, Show, Enum, Bounded)

-- | One moment of the explanation.
data Step = Step
  { heading :: Text
  , detail :: Text
  , first :: [Action]
  , second :: [Action]
  }
  deriving stock (Eq, Show)

-- | A change to one element.
data Action = Action
  { target :: Text
  , change :: Change
  }
  deriving stock (Eq, Show)

-- | What happens to an element.
data Change
  = Show
  | Hide
  | Write Text
  | Paint Tone
  | MoveTo Point
  | -- | along a pipe, from start to end; the flag says whether it stays visible
    Follow Text Bool
  | -- | the same, from end to start
    Return Text Bool
  deriving stock (Eq, Show)

-- | Every drawing has the same width, so text has the same size in all of them.
sceneWidth :: Int
sceneWidth = 480

-- Reading ---------------------------------------------------------------

-- | Reads a drawing from its text form.
parse
  :: Text
  -- ^ the height and the title
  -> [Text]
  -- ^ the lines of the body
  -> Either Text Scene
parse header body = do
  (height, title) <- numberAndRest header
  let (before, stepLines) = break isStep (filter (not . Text.null . Text.strip) body)
      (captions, shapeLines) = foldr splitCaption ([], []) before
  shapes <- traverse shape shapeLines
  steps <- traverse step (groupSteps stepLines)
  pure Scene{title, height, caption = listToMaybe captions, shapes, steps}
 where
  splitCaption line (captions, others) = case Text.stripPrefix "caption: " line of
    Just text -> (text : captions, others)
    Nothing -> (captions, line : others)

isStep :: Text -> Bool
isStep line = line == "step" || "step " `Text.isPrefixOf` line

groupSteps :: [Text] -> [(Text, [Text])]
groupSteps [] = []
groupSteps (line : rest) = (line, mine) : groupSteps others
 where
  (mine, others) = break isStep rest

numberAndRest :: Text -> Either Text (Int, Text)
numberAndRest text = case Read.signed Read.decimal (Text.stripStart text) of
  Right (number, rest) -> Right (number, Text.strip rest)
  Left _ -> Left ("expected a number in: " <> text)

pointAndRest :: Text -> Either Text (Point, Text)
pointAndRest text = do
  (x, afterX) <- numberAndRest text
  (y, rest) <- numberAndRest afterX
  pure (Point x y, rest)

wordAndRest :: Text -> (Text, Text)
wordAndRest text = Text.strip <$> Text.breakOn " " (Text.strip text)

shape :: Text -> Either Text Shape
shape line = do
  let (kind, afterKind) = wordAndRest line
      (marked, arguments) = wordAndRest afterKind
      (visible, name) = maybe (True, marked) (False,) (Text.stripPrefix "-" marked)
  (content, tone) <- splitTone arguments
  form <- case kind of
    "cube" -> do
      (point, text) <- pointAndRest content
      let (plate, label) = Text.breakOn "|" text
      pure (Cube point (Text.strip plate) (nonEmpty (Text.drop 1 label)))
    "tag" -> uncurry Tag <$> pointAndRest content
    "text" -> uncurry Label <$> pointAndRest content
    "frame" -> do
      (point, afterPoint) <- pointAndRest content
      (Point width height, text) <- pointAndRest afterPoint
      pure (Frame point width height text)
    "pipe" -> Pipe <$> path content
    "arrow" -> Arrow <$> path content
    _ -> Left ("unknown element: " <> line)
  pure Shape{name, visible, tone = fromMaybe (defaultTone form) tone, form}

defaultTone :: Form -> Tone
defaultTone form = case form of
  Cube{} -> White
  Tag{} -> White
  Label{} -> White
  Frame{} -> Ghost
  Pipe{} -> White
  Arrow{} -> White

nonEmpty :: Text -> Maybe Text
nonEmpty text
  | Text.null (Text.strip text) = Nothing
  | otherwise = Just (Text.strip text)

path :: Text -> Either Text [Point]
path = traverse corner . Text.words
 where
  corner text = case Text.splitOn "," text of
    [x, y] -> fst <$> pointAndRest (x <> " " <> y)
    _ -> Left ("expected x,y in: " <> text)

-- | Separates a colour written at the end, such as @:blue@. A misspelled colour is
-- an error, because the reader would see it as text.
splitTone :: Text -> Either Text (Text, Maybe Tone)
splitTone text = case Text.breakOnEnd ":" text of
  (before, word)
    | before == ":" || " :" `Text.isSuffixOf` before
    , not (Text.null word) && Text.all isAsciiLower word -> case toneFromName word of
        Just tone -> Right (Text.strip (Text.dropEnd 1 before), Just tone)
        Nothing -> Left ("unknown colour: " <> word)
  _ -> Right (text, Nothing)

toneFromName :: Text -> Maybe Tone
toneFromName word = lookup word [(Text.toLower (Text.show tone), tone) | tone <- [minBound ..]]

step :: (Text, [Text]) -> Either Text Step
step (line, actionLines) = do
  parsed <- concat <$> traverse actions actionLines
  pure
    Step
      { heading = Text.strip heading
      , detail = Text.strip (Text.drop 1 detail)
      , first = [action | (False, action) <- parsed]
      , second = [action | (True, action) <- parsed]
      }
 where
  (heading, detail) = Text.breakOn "|" (Text.drop 4 line)

actions :: Text -> Either Text [(Bool, Action)]
actions line = map (isSecond,) <$> parsed
 where
  stripped = Text.strip line
  isSecond = ". " `Text.isPrefixOf` stripped
  content = if isSecond then Text.strip (Text.drop 1 stripped) else stripped
  (subject, rest) = wordAndRest content
  (operator, argument) = wordAndRest rest
  only change = Right [Action subject change]
  parsed = case (subject, operator) of
    ("show", _) -> Right [Action name Show | name <- Text.words rest]
    ("hide", _) -> Right [Action name Hide | name <- Text.words rest]
    (_, "=") -> do
      (text, tone) <- splitTone argument
      Right (Action subject (Write text) : [Action subject (Paint one) | Just one <- [tone]])
    (_, ">") -> only (Follow argument True)
    (_, ">>") -> only (Follow argument False)
    (_, "<") -> only (Return argument True)
    (_, "<<") -> only (Return argument False)
    (_, "@") -> pointAndRest argument >>= only . MoveTo . fst
    _ | Just tone <- Text.stripPrefix ":" operator >>= toneFromName -> only (Paint tone)
    _ -> Left ("unknown action: " <> line)

-- Checking --------------------------------------------------------------

data Box = Box {left :: Int, top :: Int, right :: Int, bottom :: Int}

-- | The mistakes a reader would see: elements that leave the drawing, cover each
-- other or do not exist. Every step is checked, after each of its phases.
problems :: Scene -> [Text]
problems scene = unknown <> stepText <> map report (Map.toList firstSeen)
 where
  inScene text = scene.title <> ": " <> text
  names = map (.name) scene.shapes
  pipes = [shape'.name | shape' <- scene.shapes, Pipe _ <- [shape'.form]]
  allActions = concatMap (\current -> current.first <> current.second) scene.steps
  unknown =
    [ inScene ("no element called " <> action.target)
    | action <- allActions
    , action.target `notElem` names
    ]
      <> [ inScene ("no pipe called " <> pipe)
         | action <- allActions
         , Just pipe <- [followed action.change]
         , pipe `notElem` pipes
         ]
      <> [inScene ("two elements called " <> name) | (name : others) <- tails names, name `elem` others]
  stepText
    | null scene.steps = [inScene "has no steps"]
    | any (Text.null . (.detail)) scene.steps && isNothing scene.caption =
        [inScene "a step has no text"]
    | otherwise = []
  -- A mistake that stays on the screen is reported once, where it appears.
  firstSeen =
    Map.fromListWith
      (\_ earlier -> earlier)
      [(mistake, label) | (label, shapes') <- moments scene, mistake <- layout scene.height shapes']
  report (mistake, label) = inScene (label <> ": " <> mistake)
  followed change = case change of
    Follow pipe _ -> Just pipe
    Return pipe _ -> Just pipe
    Show -> Nothing
    Hide -> Nothing
    Write _ -> Nothing
    Paint _ -> Nothing
    MoveTo _ -> Nothing

-- | The drawing at rest, at the start and after each phase of each step.
moments :: Scene -> [(Text, [Shape])]
moments scene = ("start", scene.shapes) : go scene.shapes scene.steps
 where
  go _ [] = []
  go current (this : rest) =
    let middle = applyAll current this.first
        end = applyAll middle this.second
     in (this.heading <> " (1)", middle) : (this.heading <> " (2)", end) : go end rest
  paths = Map.fromList [(shape'.name, points) | shape' <- scene.shapes, Pipe points <- [shape'.form]]
  applyAll = foldl' (\current action -> map (apply paths action) current)

apply :: Map Text [Point] -> Action -> Shape -> Shape
apply paths action shape'
  | shape'.name /= action.target = shape'
  | otherwise = case action.change of
      Show -> shape'{visible = True}
      Hide -> shape'{visible = False}
      Write text -> shape'{form = rewrite text shape'.form}
      Paint tone -> shape'{tone}
      MoveTo point -> shape'{form = place point shape'.form}
      Follow pipe stays -> travel stays (lastOf =<< Map.lookup pipe paths)
      Return pipe stays -> travel stays (firstOf =<< Map.lookup pipe paths)
 where
  travel stays end = shape'{visible = stays, form = maybe id place end shape'.form}
  firstOf points = case points of
    point : _ -> Just point
    [] -> Nothing
  lastOf = firstOf . reverse

rewrite :: Text -> Form -> Form
rewrite text form = case form of
  Cube point _ label -> Cube point text label
  Tag point _ -> Tag point text
  Label point _ -> Label point text
  Frame point width height _ -> Frame point width height text
  Pipe _ -> form
  Arrow _ -> form

place :: Point -> Form -> Form
place point form = case form of
  Cube _ text label -> Cube point text label
  Tag _ text -> Tag point text
  Label _ text -> Label point text
  Frame _ width height text -> Frame point width height text
  Pipe _ -> form
  Arrow _ -> form

layout :: Int -> [Shape] -> [Text]
layout height shapes' = outside <> covered <> crossed <> cut
 where
  shown = filter (.visible) shapes'
  solids = [(shape', box) | shape' <- shown, box <- boxes shape'.form]
  outside =
    [ shape'.name <> " leaves the drawing"
    | (shape', box) <- solids <> [(shape', box) | shape' <- shown, Just box <- [frameBox shape'.form]]
    , box.left < 0 || box.right > sceneWidth || box.top < 0 || box.bottom > height
    ]
  covered =
    [ one.name <> " covers " <> other.name
    | (one, box) : rest <- tails solids
    , (other, otherBox) <- rest
    , one.name /= other.name
    , overlaps box otherBox
    ]
  crossed =
    [ line.name <> " crosses " <> shape'.name
    | line <- shown
    , (thickness, segments) <- strokes line.form
    , (shape', box) <- solids
    , blocks line.form shape'.form
    , any (\segment -> overlaps (widen thickness segment) (shrink box)) segments
    ]
  cut =
    [ frame.name <> " cuts " <> shape'.name
    | frame <- shown
    , Just border <- [frameBox frame.form]
    , (shape', box) <- solids
    , overlaps box border && not (box `inside` border)
    ]

-- | A pipe may pass under a tag and into a cube, but not through text. An arrow
-- may not pass through anything.
blocks :: Form -> Form -> Bool
blocks line form = case (line, form) of
  (Pipe _, Label{}) -> True
  (Pipe _, _) -> False
  (Arrow _, _) -> True
  _ -> False

strokes :: Form -> [(Int, [Box])]
strokes form = case form of
  Pipe points -> [(9, segmentsOf points)]
  Arrow points -> [(1, segmentsOf points)]
  Cube{} -> []
  Tag{} -> []
  Label{} -> []
  Frame{} -> []
 where
  segmentsOf points = zipWith segment points (drop 1 points)
  segment (Point x y) (Point x' y') = Box (min x x') (min y y') (max x x') (max y y')

boxes :: Form -> [Box]
boxes form = case form of
  Cube point@(Point x y) text label ->
    centred point (max 110 (tagWidth text)) 120
      : [centred (Point x (y + 86)) (textWidth name) 24 | Just name <- [label]]
  Tag point text -> [centred point (tagWidth text) 34]
  Label point text -> [centred point (textWidth text) 24]
  Frame{} -> []
  Pipe _ -> []
  Arrow _ -> []

frameBox :: Form -> Maybe Box
frameBox form = case form of
  Frame (Point x y) width height _ -> Just (Box x y (x + width) (y + height))
  _ -> Nothing

centred :: Point -> Int -> Int -> Box
centred (Point x y) width height =
  Box (x - width `div` 2) (y - height `div` 2) (x + width `div` 2) (y + height `div` 2)

-- | The player computes the same widths: see @tagWidth@ in @player.js@.
tagWidth :: Text -> Int
tagWidth text = max 40 (textWidth text + 20)

textWidth :: Text -> Int
textWidth text = 12 * Text.length text

overlaps :: Box -> Box -> Bool
overlaps one other =
  one.left < other.right && other.left < one.right && one.top < other.bottom && other.top < one.bottom

inside :: Box -> Box -> Bool
inside inner outer =
  inner.left >= outer.left
    && inner.right <= outer.right
    && inner.top >= outer.top
    && inner.bottom <= outer.bottom

widen :: Int -> Box -> Box
widen amount box = Box (box.left - amount) (box.top - amount) (box.right + amount) (box.bottom + amount)

shrink :: Box -> Box
shrink = widen (-3)
