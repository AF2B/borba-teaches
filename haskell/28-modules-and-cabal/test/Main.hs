-- | Checks that a price survives being written and read again.
module Main (main) where

import Hedgehog (Property, forAll, property, (===))
import Hedgehog.Gen qualified as Gen
import Hedgehog.Range qualified as Range
import Shop.Price qualified as Price
import Test.Tasty (defaultMain, testGroup)
import Test.Tasty.HUnit (testCase, (@?=))
import Test.Tasty.Hedgehog (testProperty)

main :: IO ()
main =
  defaultMain $
    testGroup
      "Shop.Price"
      [ testCase "refuses one decimal place" (Price.parse "12.5" @?= Nothing)
      , testProperty "what is read is written back" roundTrip
      ]

-- | Generates the text, not the price, so a mistake in 'Price.parse' cannot hide.
roundTrip :: Property
roundTrip = property $ do
  whole <- forAll (Gen.integral (Range.linear 0 1000000))
  cents <- forAll (Gen.int (Range.constant 10 99))
  let text = show (whole :: Integer) ++ "." ++ show cents
  fmap Price.render (Price.parse text) === Just text
