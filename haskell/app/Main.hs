module Main (main) where

import Aoc (Day (..), Outcome (..), Test (..))
import Cli
import Control.Exception (SomeException, displayException, evaluate, try)
import Control.Monad (forM, when)
import Days (days)
import GHC.Clock (getMonotonicTimeNSec)
import System.Directory (doesFileExist)
import System.Environment (getArgs)
import System.Exit (exitFailure)
import Text.Printf (printf)

main :: IO ()
main = do
  args <- getArgs
  case args of
    ["run", day] -> withDay day runDay
    ["test"] -> testDays (map fst days)
    ["test", day] -> withDay day (testDays . pure)
    _ -> usage

lookupDay :: Int -> IO Day
lookupDay day = maybe notImplemented pure (lookup day days)
  where
    notImplemented = failWith ("Day " ++ show day ++ " is not implemented yet.")

readInput :: Int -> IO (Maybe String)
readInput day = do
  exists <- doesFileExist (inputPath day)
  if exists then Just <$> readFileStrict (inputPath day) else pure Nothing

-- Run

runDay :: Int -> IO ()
runDay day = do
  putStrLn (bold (blue ("---- Advent of Code Day " ++ show day ++ " ----")))
  solution <- lookupDay day
  input <- readInput day >>= maybe (failWith ("Could not read input file: " ++ inputPath day)) pure
  runPart "Part 1:" (solvePart1 solution input)
  runPart "Part 2:" (solvePart2 solution input)

runPart :: String -> String -> IO ()
runPart label answer = do
  start <- getMonotonicTimeNSec
  _ <- evaluate (length answer)
  end <- getMonotonicTimeNSec
  putStrLn (green label ++ " " ++ answer ++ " " ++ yellow ("(" ++ formatDuration (end - start) ++ ")"))

formatDuration :: (Integral a) => a -> String
formatDuration nanoseconds
  | ns < 1e3 = printf "%.0fns" ns
  | ns < 1e6 = printf "%.2fµs" (ns / 1e3)
  | ns < 1e9 = printf "%.2fms" (ns / 1e6)
  | otherwise = printf "%.2fs" (ns / 1e9)
  where
    ns = fromIntegral nanoseconds :: Double

-- Test

testDays :: [Int] -> IO ()
testDays selected = do
  outcomes <- concat <$> mapM testDay selected
  let failures = length [() | Fail _ <- outcomes]
  printf "\n%d passed, %d failed\n" (length outcomes - failures) failures
  when (failures > 0) exitFailure

testDay :: Int -> IO [Outcome]
testDay day = do
  putStrLn (cyan ("Running tests for Day " ++ padDay day ++ "..."))
  solution <- lookupDay day
  input <- readInput day
  forM (dayTests solution) $ \test -> do
    outcome <- runSafely (runTest test input)
    putStrLn ("  " ++ testName test ++ " ... " ++ describe outcome)
    pure outcome
  where
    describe Pass = green "ok"
    describe (Fail reason) = red ("FAILED: " ++ reason)

runSafely :: Outcome -> IO Outcome
runSafely outcome = either crashed id <$> try (evaluate outcome)
  where
    crashed :: SomeException -> Outcome
    crashed = Fail . displayException
