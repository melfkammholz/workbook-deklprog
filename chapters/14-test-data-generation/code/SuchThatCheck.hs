import Data.List (nub)
import Workbook.Check hiding (suchThat)
import SuchThat

main :: IO ()
main = runChecks
  [ prop "every value of suchThat g even is even" $
      forAll (arbitrary `suchThat` even) (\x -> even (x :: Int))
  , prop "every value of suchThat g (> 90) is > 90" $
      forAll (choose (1, 100) `suchThat` (> 90)) (\x -> (x :: Int) > 90)
  , prop "values come from the generator" $
      forAll (elements "abcdef" `suchThat` (`elem` "aeiou")) (`elem` "ae")
  , checkIO "suchThat g p gives different values, not always the same one" $ do
      xs <- generate (vectorOf 50 (choose (1, 100) `suchThat` even)) :: IO [Int]
      pure (length (nub xs) > 5)
  , checkIO "suchThat g (const True) keeps what g gives" $ do
      xs <- generate (vectorOf 20 (pure 'x' `suchThat` const True))
      pure (xs == replicate 20 'x')
  ]
