module Util
  ( Point,
    readInt,
    intLines,
    numbers,
    splitOn,
    paragraphs,
    grid,
    neighbours4,
    neighbours8,
  )
where

import Data.Char (isDigit, ord)
import Data.List (foldl', stripPrefix)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map

-- | (row, column), with (0, 0) in the top left corner.
type Point = (Int, Int)

readInt :: String -> Int
readInt text = case text of
  '-' : digits@(_ : _) -> negate (natural digits)
  _ : _ -> natural text
  [] -> notAnInteger
  where
    natural = foldl' step 0
    step total char
      | isDigit char = total * 10 + (ord char - ord '0')
      | otherwise = notAnInteger
    notAnInteger = error ("readInt: not an integer: " ++ show text)

intLines :: String -> [Int]
intLines = map readInt . lines

-- | Every integer in the text, ignoring everything else: @"x=3, y=-4"@ gives @[3, -4]@
numbers :: String -> [Int]
numbers text = case text of
  [] -> []
  '-' : rest@(next : _) | isDigit next -> number negate rest
  next : _ | isDigit next -> number id text
  _ : rest -> numbers rest
  where
    number sign digitsAndRest =
      let (digits, remaining) = span isDigit digitsAndRest
       in sign (readInt digits) : numbers (dropWhile (== '-') remaining)

splitOn :: String -> String -> [String]
splitOn "" _ = error "splitOn: empty separator"
splitOn separator text = go "" text
  where
    go chunk [] = [reverse chunk]
    go chunk remaining@(next : rest) = case stripPrefix separator remaining of
      Just afterSeparator -> reverse chunk : go "" afterSeparator
      Nothing -> go (next : chunk) rest

paragraphs :: String -> [String]
paragraphs = filter (not . null) . splitOn "\n\n"

grid :: String -> Map Point Char
grid text =
  Map.fromList
    [ ((row, column), cell)
      | (row, line) <- zip [0 ..] (lines text),
        (column, cell) <- zip [0 ..] line
    ]

neighbours4 :: Point -> [Point]
neighbours4 (row, column) =
  [(row - 1, column), (row + 1, column), (row, column - 1), (row, column + 1)]

neighbours8 :: Point -> [Point]
neighbours8 (row, column) =
  [ (row + rowOffset, column + columnOffset)
    | rowOffset <- [-1, 0, 1],
      columnOffset <- [-1, 0, 1],
      (rowOffset, columnOffset) /= (0, 0)
  ]
