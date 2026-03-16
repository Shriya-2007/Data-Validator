{-# LANGUAGE OverloadedStrings #-}

module Rules where

import Data.Text (Text)
import qualified Data.Text as T

-- A Rule takes any value of type 'a'
-- and returns either an error Text or the value back
type Rule a = a -> Either Text a

-- Check that a text field is not empty
notEmpty :: Rule Text
notEmpty val
    | T.null val = Left "Field cannot be empty"
    | otherwise  = Right val

-- Check that text is at least n characters long
minLength :: Int -> Rule Text
minLength n val
    | T.length val < n = Left ("Must be at least " <> T.pack (show n) <> " characters long")
    | otherwise        = Right val

-- Check that text is not too long
maxLength :: Int -> Rule Text
maxLength n val
    | T.length val > n = Left ("Must be no more than " <> T.pack (show n) <> " characters long")
    | otherwise        = Right val

-- Check that a number is between lo and hi
inRange :: (Ord a, Show a) => a -> a -> Rule a
inRange lo hi val
    | val < lo  = Left ("Value is too low. Minimum is " <> T.pack (show lo))
    | val > hi  = Left ("Value is too high. Maximum is " <> T.pack (show hi))
    | otherwise = Right val

-- Basic email validation
validEmail :: Rule Text
validEmail email
    | T.isInfixOf "@" email && T.isInfixOf "." email = Right email
    | otherwise = Left "Invalid email format (must contain @ and .)"

-- Check that text has no spaces (useful for usernames, codes)
noSpaces :: Rule Text
noSpaces val
    | T.isInfixOf " " val = Left "Must not contain spaces"
    | otherwise           = Right val

-- Check that text starts with a capital letter (useful for names)
startsWithCapital :: Rule Text
startsWithCapital val
    | T.null val = Left "Field is empty"
    | T.toUpper first == first && first /= T.toLower first = Right val
    | otherwise = Left "Must start with a capital letter"
    where
        first = T.take 1 val
