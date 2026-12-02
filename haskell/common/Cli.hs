module Cli
  ( usage,
    withDay,
    padDay,
    dayPath,
    inputPath,
    readFileStrict,
    success,
    failWith,
    bold,
    red,
    green,
    yellow,
    blue,
    cyan,
  )
where

import Control.Exception (evaluate)
import System.Exit (exitFailure)
import System.IO (hPutStrLn, stderr)
import Text.Printf (printf)
import Text.Read (readMaybe)

usage :: IO a
usage = putStr text >> exitFailure
  where
    text =
      unlines
        [ "Usage: aoc <command>",
          "",
          "  run <day>       Run a day's solution against its input",
          "  test [day]      Test one day's solution, or all days",
          "  create [day]    Create template files for a day (next day if omitted)",
          "  reset           Remove all day and input files"
        ]

withDay :: String -> (Int -> IO ()) -> IO ()
withDay arg action = case readMaybe arg of
  Just day | day >= 1 && day <= 25 -> action day
  _ -> failWith ("Not a valid day: " ++ arg)

padDay :: Int -> String
padDay = printf "%02d"

dayPath :: Int -> FilePath
dayPath day = "src/Days/Day" ++ padDay day ++ ".hs"

inputPath :: Int -> FilePath
inputPath day = "inputs/day" ++ padDay day ++ ".txt"

readFileStrict :: FilePath -> IO String
readFileStrict path = do
  content <- readFile path
  _ <- evaluate (length content)
  pure content

success :: String -> IO ()
success message = putStrLn (green "Success:" ++ " " ++ message)

failWith :: String -> IO a
failWith message = hPutStrLn stderr (red "Error:" ++ " " ++ message) >> exitFailure

ansi :: String -> String -> String
ansi code text = "\ESC[" ++ code ++ "m" ++ text ++ "\ESC[0m"

bold, red, green, yellow, blue, cyan :: String -> String
bold = ansi "1"
red = ansi "31"
green = ansi "32"
yellow = ansi "33"
blue = ansi "94"
cyan = ansi "36"
