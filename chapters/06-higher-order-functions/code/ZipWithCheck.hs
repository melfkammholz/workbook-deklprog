{-# LANGUAGE ScopedTypeVariables #-}
import Data.List (sort)
import Prelude hiding (zip, zipWith)
import qualified Prelude as P
import Workbook.Check
import ZipWith

main :: IO ()
main = runChecks
  [ eq "zipWith (+) [1, 2, 3] [10, 20, 30]" (zipWith (+) [1, 2, 3] [10, 20, 30 :: Int]) [11, 22, 33]
  , eq "zipWith (-) [5, 5] [1, 2, 3]"       (zipWith (-) [5, 5] [1, 2, 3 :: Int]) [4, 3]
  , eq "zipWith (-) [5, 5, 5] [1]"          (zipWith (-) [5, 5, 5] [1 :: Int]) [4]
  , prop "zipWith agrees with the Prelude"  $ \(Fn2 (f :: Int -> Bool -> Int)) xs ys ->
      zipWith f xs ys == P.zipWith f xs ys
  , eq "zip [1, 2, 3] \"ab\""               (zip [1, 2, 3 :: Int] "ab") [(1, 'a'), (2, 'b')]
  , prop "zip agrees with the Prelude"      $ \(xs :: [Int]) (ys :: [Bool]) -> zip xs ys == P.zip xs ys
  , eq "isSorted []"                        (isSorted ([] :: [Int])) True
  , eq "isSorted [1]"                       (isSorted [1 :: Int]) True
  , eq "isSorted [1, 2, 2, 5]"              (isSorted [1, 2, 2, 5 :: Int]) True
  , eq "isSorted [1, 3, 2]"                 (isSorted [1, 3, 2 :: Int]) False
  , eq "isSorted [2, 1, 3]"                 (isSorted [2, 1, 3 :: Int]) False
  , prop "isSorted xs == (sort xs == xs)"   $ \(xs :: [Int]) -> isSorted xs == (sort xs == xs)
  , prop "isSorted (sort xs)"               $ \(xs :: [Int]) -> isSorted (sort xs)
  ]
