{-# LANGUAGE OverloadedStrings #-}

module Api where

import Data.Aeson (encode, object, (.=), ToJSON, toJSON)
import qualified Data.ByteString.Lazy  as BL
import qualified Data.ByteString       as BS
import Data.Text (Text)
import qualified Data.Text             as T
import qualified Data.Text.Encoding    as TE
import Network.HTTP.Types
import Network.HTTP.Types.Header
import Network.Wai
import Network.Wai.Handler.Warp        (run)
import Network.Wai.Middleware.Cors
import Parser
import CsvExport
import Validator (User(..))
import qualified Data.Vector           as V

-- JSON response types
data RowDetail = RowDetail
  { rowNum  :: Int
  , status  :: String
  , message :: String
  }

instance ToJSON RowDetail where
  toJSON r = object
    [ "rowNum"  .= rowNum  r
    , "status"  .= status  r
    , "message" .= message r
    ]

data ValidationResponse = ValidationResponse
  { totalRows   :: Int
  , validRows   :: Int
  , invalidRows :: Int
  , passRate    :: Int
  , rowDetails  :: [RowDetail]
  }

instance ToJSON ValidationResponse where
  toJSON r = object
    [ "totalRows"   .= totalRows   r
    , "validRows"   .= validRows   r
    , "invalidRows" .= invalidRows r
    , "passRate"    .= passRate    r
    , "rowDetails"  .= rowDetails  r
    ]

-- Build response from results
buildResponse :: [RowResult] -> ValidationResponse
buildResponse resultList = ValidationResponse
  { totalRows   = total
  , validRows   = valid
  , invalidRows = invalid
  , passRate    = if total == 0 then 0 else (valid * 100) `div` total
  , rowDetails  = map toDetail resultList
  }
  where
    total   = length resultList
    valid   = length [() | RowValid   _ _ <- resultList]
    invalid = length [() | RowInvalid _ _ <- resultList]

toDetail :: RowResult -> RowDetail
toDetail (RowValid n user) = RowDetail n "pass"
  (T.unpack (userName user)
  ++ " | " ++ T.unpack (userEmail user)
  ++ " | age: " ++ show (userAge user))
toDetail (RowInvalid n err) = RowDetail n "fail" (T.unpack err)

-- Main WAI application
app :: Application
app request respond = do
  let path   = pathInfo request
  let method = requestMethod request
  body <- lazyRequestBody request
  case (method, path) of

    -- Validate CSV
    ("POST", ["validate", "csv"]) -> do
      results <- processCSVBytes body
      let resp = buildResponse (V.toList results)
      respond $ responseLBS status200
        [(hContentType, "application/json")]
        (encode resp)

    -- Validate JSON
    ("POST", ["validate", "json"]) -> do
      results <- processJSONBytes body
      let resp = buildResponse (V.toList results)
      respond $ responseLBS status200
        [(hContentType, "application/json")]
        (encode resp)

    -- Download valid CSV
    ("POST", ["download", "valid"]) -> do
      results <- processCSVBytes body
      let csv = generateValidCSV (V.toList results)
      respond $ responseLBS status200
        [ (hContentType,        "text/csv")
        , (hContentDisposition, "attachment; filename=valid.csv")
        ] csv

    -- Download invalid CSV
    ("POST", ["download", "invalid"]) -> do
      results <- processCSVBytes body
      let csv = generateInvalidCSV (V.toList results)
      respond $ responseLBS status200
        [ (hContentType,        "text/csv")
        , (hContentDisposition, "attachment; filename=invalid.csv")
        ] csv

    -- 404 for everything else
    _ -> respond $ responseLBS status404
      [(hContentType, "application/json")]
      (encode (object ["error" .= ("Not found" :: String)]))

-- CORS middleware
corsPolicy :: CorsResourcePolicy
corsPolicy = simpleCorsResourcePolicy
  { corsOrigins        = Nothing
  , corsMethods        = ["GET", "POST", "OPTIONS"]
  , corsRequestHeaders = ["Content-Type"]
  }

-- Start server
startServer :: IO ()
startServer = do
  putStrLn "=========================================="
  putStrLn "  Data Validator running..."
  putStrLn "  Open static/index.html in your browser"
  putStrLn "=========================================="
  run 8080 (cors (const $ Just corsPolicy) app)


  