{-# LANGUAGE ScopedTypeVariables #-}
import Prelude hiding (head, last, init, tail, (!!), minimum, maximum)
import qualified Prelude as P
import Workbook.Check
import PartialFunctions

main :: IO ()
main = runChecks
  [ eq "head [3, 1, 2] = 3"             (head [3, 1, 2 :: Int]) 3
  , eq "last [3, 1, 2] = 2"             (last [3, 1, 2 :: Int]) 2
  , eq "last [7] = 7"                   (last [7 :: Int]) 7
  , eq "init [3, 1, 2] = [3, 1]"        (init [3, 1, 2 :: Int]) [3, 1]
  , eq "init [7] = []"                  (init [7 :: Int]) []
  , eq "tail [3, 1, 2] = [1, 2]"        (tail [3, 1, 2 :: Int]) [1, 2]
  , eq "tail [7] = []"                  (tail [7 :: Int]) []
  , prop "init xs ++ [last xs] = xs"    $ \(NonEmpty (xs :: [Int])) -> init xs ++ [last xs] == xs
  , prop "head xs : tail xs = xs"       $ \(NonEmpty (xs :: [Int])) -> head xs : tail xs == xs
  , eq "\"abc\" !! 0 = 'a'"             ("abc" !! 0) 'a'
  , eq "\"abc\" !! 2 = 'c'"             ("abc" !! 2) 'c'
  , prop "(!!) agrees with the Prelude" $ \(NonEmpty (xs :: [Int])) ->
      forAll (choose (0, length xs - 1)) $ \i -> xs !! i == xs P.!! i
  , eq "minimum [3, 1, 2] = 1"          (minimum [3, 1, 2 :: Int]) 1
  , eq "maximum [-3, -5] = -3"          (maximum [-3, -5 :: Int]) (-3)
  , prop "minimum agrees with the Prelude" $ \(NonEmpty (xs :: [Int])) -> minimum xs == P.minimum xs
  , prop "maximum agrees with the Prelude" $ \(NonEmpty (xs :: [Int])) -> maximum xs == P.maximum xs
  , eq "fromJust (Just 'x') = 'x'"      (fromJust (Just 'x')) 'x'
  ]
