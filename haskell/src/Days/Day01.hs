module Days.Day01 (day) where

import Aoc
import Data.List (sortOn)
import Data.Map.Strict qualified as M
import Data.Ord (Down (..))

day :: Day
day = mkDay part1 part2 tests

counts :: (Ord a) => [a] -> [(a, Int)]
counts = M.toList . M.fromListWith (+) . map (,1)

nBy :: (Ord a, Ord k) => (Int -> k) -> Int -> [a] -> [a]
nBy key n = map fst . take n . sortOn (key . snd) . counts

top3, bot3 :: (Ord a) => [a] -> [a]
top3 = nBy Down 3
bot3 = nBy id 3

part1 :: String -> Int
part1 input = product $ top3 (intLines input)

part2 :: String -> Int
part2 input = product $ bot3 (intLines input)

tests :: [Test]
tests =
  [ example "part 1" part1 exampleInput 186276,
    example "part 2" part2 exampleInput 193050,
    onInput "part 1 input" part1 329571312,
    onInput "part 2 input" part2 158870400
  ]

exampleInput :: String
exampleInput =
  unlines
    [ "57",
      "57",
      "55",
      "57",
      "76",
      "78",
      "57",
      "45",
      "43",
      "78",
      "43",
      "76",
      "43",
      "78",
      "57",
      "45",
      "57",
      "76",
      "43",
      "43",
      "76"
    ]
