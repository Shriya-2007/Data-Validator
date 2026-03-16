{-# LANGUAGE OverloadedStrings #-}

module CsvExport where

import Data.Text (Text)
import qualified Data.Text    as T
import qualified Data.ByteString.Lazy as BL
import Data.Csv
import qualified Data.Vector as V
import Parser
import Validator

-- A row for the valid CSV output
data ValidRow = ValidRow
  { vRowNum :: Int
  , vName   :: Text
  , vEmail  :: Text
  , vAge    :: Int
  }

-- A row for the invalid CSV output
data InvalidRow = InvalidRow
  { iRowNum :: Int
  , iReason :: Text
  }

instance ToNamedRecord ValidRow where
  toNamedRecord r = namedRecord
    [ "row"    .= vRowNum r
    , "name"   .= vName   r
    , "email"  .= vEmail  r
    , "age"    .= vAge    r
    , "status" .= ("PASS" :: Text)
    ]

instance ToNamedRecord InvalidRow where
  toNamedRecord r = namedRecord
    [ "row"    .= iRowNum r
    , "reason" .= iReason r
    , "status" .= ("FAIL" :: Text)
    ]

instance DefaultOrdered ValidRow where
  headerOrder _ = header ["row", "name", "email", "age", "status"]

instance DefaultOrdered InvalidRow where
  headerOrder _ = header ["row", "reason", "status"]

-- Generate valid CSV bytes
generateValidCSV :: [RowResult] -> BL.ByteString
generateValidCSV results = encodeDefaultOrderedByName rows
  where
    rows = [ ValidRow n (userName u) (userEmail u) (userAge u)
           | RowValid n u <- results ]

-- Generate invalid CSV bytes
generateInvalidCSV :: [RowResult] -> BL.ByteString
generateInvalidCSV results = encodeDefaultOrderedByName rows
  where
    rows = [ InvalidRow n err
           | RowInvalid n err <- results ]


