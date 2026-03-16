{-# LANGUAGE OverloadedStrings #-}

module Parser where

import Data.Text (Text)
import qualified Data.Text           as T
import qualified Data.Vector         as V
import qualified Data.ByteString.Lazy as BL
import Data.Csv (FromNamedRecord, parseNamedRecord, decodeByName, (.:))
import Data.Aeson (FromJSON, parseJSON, eitherDecode, withObject, Value(..))
import Data.Aeson.Types (Parser)
import qualified Data.Aeson.Types    as AT
import Data.Scientific (toBoundedInteger)
import Validator

-- Raw row from CSV or JSON
data RawRow = RawRow
  { rawName  :: !Text
  , rawEmail :: !Text
  , rawAge   :: !Text
  } deriving (Show)

-- CSV parsing
instance FromNamedRecord RawRow where
  parseNamedRecord r = RawRow
    <$> r .: "name"
    <*> r .: "email"
    <*> r .: "age"

-- JSON parsing
instance FromJSON RawRow where
  parseJSON = withObject "RawRow" $ \o -> RawRow
    <$> o AT..: "name"
    <*> o AT..: "email"
    <*> (o AT..: "age" >>= parseAgeJSON)

-- Age in JSON can be number or string
parseAgeJSON :: Value -> Parser Text
parseAgeJSON (Number n) = return $ T.pack (show (round n :: Int))
parseAgeJSON (String s) = return s
parseAgeJSON _          = fail "age must be a number or string"

-- Convert Text age to Int
parseAge :: Text -> Either Text Int
parseAge t = case reads (T.unpack t) of
  [(n, "")] -> Right n
  _         -> Left ("Invalid age: '" <> t <> "' is not a number")

-- Result for each row
data RowResult
  = RowValid   Int User
  | RowInvalid Int Text
  deriving (Show)

-- Validate one raw row
validateRawRow :: Int -> RawRow -> RowResult
validateRawRow rowNum raw =
  case parseAge (rawAge raw) of
    Left err  -> RowInvalid rowNum err
    Right age -> case validateUser (rawName raw) (rawEmail raw) age of
      Left err   -> RowInvalid rowNum err
      Right user -> RowValid   rowNum user

-- Process CSV bytes
processCSVBytes :: BL.ByteString -> IO (V.Vector RowResult)
processCSVBytes contents =
  case decodeByName contents of
    Left err        -> do
      putStrLn ("CSV parse error: " ++ err)
      return V.empty
    Right (_, rows) ->
      return $ V.imap (\i row -> validateRawRow (i + 1) row) rows

-- Process JSON bytes
processJSONBytes :: BL.ByteString -> IO (V.Vector RowResult)
processJSONBytes contents =
  case eitherDecode contents of
    Left err   -> do
      putStrLn ("JSON parse error: " ++ err)
      return V.empty
    Right rows ->
      return $ V.imap (\i row -> validateRawRow (i + 1) row) (V.fromList rows)

-- Process CSV file
processCSV :: FilePath -> IO (V.Vector RowResult)
processCSV path = BL.readFile path >>= processCSVBytes