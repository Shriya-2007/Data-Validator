{-# LANGUAGE OverloadedStrings #-}

module Validator where

import Data.Text (Text)
import qualified Data.Text as T
import Rules

runRules :: [Rule a] -> a -> Either Text a
runRules []     val = Right val
runRules (r:rs) val = case r val of
  Left err -> Left err
  Right v  -> runRules rs v

validateName :: Text -> Either Text Text
validateName val = runRules
  [notEmpty, minLength 2, maxLength 50, startsWithCapital] val

validateUsername :: Text -> Either Text Text
validateUsername val = runRules
  [notEmpty, minLength 3, maxLength 20, noSpaces] val

validateEmail :: Text -> Either Text Text
validateEmail val = runRules
  [notEmpty, validEmail] val

validateAge :: Int -> Either Text Int
validateAge val = runRules
  [inRange 0 120] val

data User = User
  { userName  :: Text
  , userEmail :: Text
  , userAge   :: Int
  } deriving (Show)

validateUser :: Text -> Text -> Int -> Either Text User
validateUser name email age =
  case validateName name of
    Left err -> Left err
    Right n  -> case validateEmail email of
      Left err -> Left err
      Right e  -> case validateAge age of
        Left err -> Left err
        Right a  -> Right (User n e a)