module Days.Day02 (day) where

import Aoc
import Data.Char (isSpace)
import Data.List (find, sortOn, unfoldr)
import Data.Map.Strict (Map)
import Data.Map.Strict qualified as Map
import Data.Ord (Down (..))

day :: Day
day = mkDay part1 part2 tests

data Color = Red | Orange | Yellow | Green | Blue | Violet
  deriving (Show, Eq, Ord, Enum, Bounded)

color :: Char -> Color
color char = case char of
  'r' -> Red
  'o' -> Orange
  'y' -> Yellow
  'g' -> Green
  'b' -> Blue
  'v' -> Violet
  _ -> error ("color: unknown waypoint " ++ show char)

program :: String -> [Color]
program = map color . filter (not . isSpace)

distance :: Color -> Color -> Int
distance from to = (fromEnum to - fromEnum from - 1) `mod` cycleLength + 1
  where
    cycleLength = length [minBound .. maxBound :: Color]

totalDistance :: [Color] -> Int
totalDistance stops = sum (zipWith distance (Red : stops) stops)

part1 :: String -> Int
part1 = totalDistance . program

part2 :: String -> Int
part2 = totalDistance . rearrange . program

rearrange :: [Color] -> [Color]
rearrange stops = unfoldr takeFurthest (Red, tally stops)

takeFurthest :: (Color, Map Color Int) -> Maybe (Color, (Color, Map Color Int))
takeFurthest (here, remaining) = do
  next <- find (`Map.member` remaining) (furthestFirst here)
  pure (next, (next, takeOne next remaining))

furthestFirst :: Color -> [Color]
furthestFirst here = sortOn (Down . distance here) [minBound .. maxBound]

tally :: [Color] -> Map Color Int
tally stops = Map.fromListWith (+) [(stop, 1) | stop <- stops]

takeOne :: Color -> Map Color Int -> Map Color Int
takeOne = Map.update decrement
  where
    decrement count
      | count > 1 = Just (count - 1)
      | otherwise = Nothing

tests :: [Test]
tests =
  [ example "part 1 obbvb" part1 "obbvb" 16,
    example "part 1 roygbv" part1 "roygbv" 11,
    example "part 1 vbgyor" part1 "vbgyor" 30,
    example "part 1 vvvvvv" part1 "vvvvvv" 35,
    onInput "part 1 input" part1 3568,
    example "rearrange rybryb" (rearrange . program) "rybryb" (program "rrbbyy"),
    example "rearrange vrvbvg" (rearrange . program) "vrvbvg" (program "rvvvbg"),
    example "part 2 rybryb" part2 "rybryb" 32,
    example "part 2 vrvbvg" part2 "vrvbvg" 33,
    example "part 2 groovyyoyo" part2 "groovyyoyo" 55,
    example "part 2 roygbv x3" part2 "roygbvroygbvroygbv" 103,
    onInput "part 2 input" part2 5845
  ]
