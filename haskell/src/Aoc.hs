module Aoc
  ( Day (..)
  , Test (..)
  , Outcome (..)
  , Answer (..)
  , mkDay
  , example
  , onInput
  , module Util
  )
where

import Util

data Day = Day
  { solvePart1 :: String -> String
  , solvePart2 :: String -> String
  , dayTests :: [Test]
  }

data Outcome = Pass | Fail String

data Test = Test
  { testName :: String
  , runTest :: Maybe String -> Outcome
  }

class Answer a where
  render :: a -> String

instance Answer Int where
  render = show

instance Answer Integer where
  render = show

instance Answer String where
  render = id

mkDay :: (Answer a, Answer b) => (String -> a) -> (String -> b) -> [Test] -> Day
mkDay part1 part2 = Day (render . part1) (render . part2)

example :: (Eq a, Show a) => String -> (String -> a) -> String -> a -> Test
example name solve input expected =
  Test name (const (check (solve input) expected))

onInput :: (Eq a, Show a) => String -> (String -> a) -> a -> Test
onInput name solve expected = Test name checkInput
  where
    checkInput Nothing = Fail "input file is missing"
    checkInput (Just input) = check (solve input) expected

check :: (Eq a, Show a) => a -> a -> Outcome
check actual expected
  | actual == expected = Pass
  | otherwise = Fail ("expected " ++ show expected ++ ", got " ++ show actual)
