{-# LANGUAGE ScopedTypeVariables #-}
import Workbook.Check
import MonadZero

main :: IO ()
main = runChecks
  [ eq "guardMaybe True = Just ()"       (guardMaybe True) (Just ())
  , eq "guardMaybe False = Nothing"      (guardMaybe False) Nothing
  , eq "mzero :: Maybe Int"              (mzero :: Maybe Int) Nothing
  , eq "mzero :: [Int]"                  (mzero :: [Int]) []
  , eq "guard True :: Maybe ()"          (guard True :: Maybe ()) (Just ())
  , eq "guard False :: Maybe ()"         (guard False :: Maybe ()) Nothing
  , eq "guard True :: [()]"              (guard True :: [()]) [()]
  , eq "guard False :: [()]"             (guard False :: [()]) []
  , eq "7 `safeDiv` 2 :: Maybe Int"      (7 `safeDiv` 2 :: Maybe Int) (Just 3)
  , eq "1 `safeDiv` 0 :: Maybe Int"      (1 `safeDiv` 0 :: Maybe Int) Nothing
  , eq "7 `safeDiv` 2 :: [Int]"          (7 `safeDiv` 2 :: [Int]) [3]
  , eq "1 `safeDiv` 0 :: [Int]"          (1 `safeDiv` 0 :: [Int]) []
  ]
