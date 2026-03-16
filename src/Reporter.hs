{-# LANGUAGE OverloadedStrings #-}

module Reporter where

import Data.Text (Text)
import qualified Data.Text    as T
import qualified Data.Text.IO as TIO
import Parser
import Validator

divider :: IO ()
divider = putStrLn (replicate 60 '-')

thickDivider :: IO ()
thickDivider = putStrLn (replicate 60 '=')

printHeader :: IO ()
printHeader = do
  thickDivider
  putStrLn "        DATA VALIDATOR - VALIDATION REPORT"
  thickDivider

printResult :: RowResult -> IO ()
printResult (RowValid rowNum user) = do
  putStr ("Row " ++ padNum rowNum ++ " | PASS | ")
  TIO.putStr (padText 15 (userName user))
  TIO.putStr " | "
  TIO.putStr (padText 25 (userEmail user))
  TIO.putStr " | age: "
  putStrLn (show (userAge user))
printResult (RowInvalid rowNum err) = do
  putStr ("Row " ++ padNum rowNum ++ " | FAIL | ")
  TIO.putStrLn err

printAllResults :: [RowResult] -> IO ()
printAllResults results = do
  printHeader
  divider
  putStrLn "Row    | Status | Details"
  divider
  mapM_ printResult results
  thickDivider

printSummary :: [RowResult] -> IO ()
printSummary results = do
  let total   = length results
      valid   = length [() | RowValid   _ _ <- results]
      invalid = length [() | RowInvalid _ _ <- results]
      pct     = if total == 0 then 0 else (valid * 100) `div` total
  putStrLn "  SUMMARY"
  divider
  putStrLn ("  Total rows  : " ++ show total)
  putStrLn ("  Passed      : " ++ show valid)
  putStrLn ("  Failed      : " ++ show invalid)
  putStrLn ("  Pass rate   : " ++ show pct ++ "%")
  thickDivider

printInvalidOnly :: [RowResult] -> IO ()
printInvalidOnly results = do
  let invalids = [r | r@(RowInvalid _ _) <- results]
  if null invalids
    then putStrLn "  No invalid rows found!"
    else do
      putStrLn "  FAILED ROWS"
      divider
      mapM_ printResult invalids

padNum :: Int -> String
padNum n
  | n < 10    = " " ++ show n
  | otherwise = show n

padText :: Int -> Text -> Text
padText n t
  | T.length t >= n = T.take n t
  | otherwise       = t <> T.replicate (n - T.length t) " "