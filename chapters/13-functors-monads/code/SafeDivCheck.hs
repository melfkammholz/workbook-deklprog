import Workbook.Check
import SafeDiv

main :: IO ()
main = runChecks
  [ eq "7 `safeDiv` 2 = Just 3"  (7 `safeDiv` 2) (Just 3)
  , eq "0 `safeDiv` 5 = Just 0"  (0 `safeDiv` 5) (Just 0)
  , eq "1 `safeDiv` 0 = Nothing" (1 `safeDiv` 0) Nothing
  , prop "x `safeDiv` 0 = Nothing" $ \x -> x `safeDiv` 0 == Nothing
  , prop "x `safeDiv` y = Just (x `div` y) for y /= 0" $ \x (NonZero y) ->
      x `safeDiv` y == Just (x `div` y)
  , checkIO "safeDiv is written without (>>=) and do" $ do
      tokens <- definitionTokens "safeDiv" <$> sourceFile "SafeDiv.hs"
      pure (not (null tokens) && all (`notElem` tokens) [">>=", "=<<", "do"])
  ]
