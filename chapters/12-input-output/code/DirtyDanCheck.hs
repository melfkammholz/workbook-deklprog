import Data.List (isInfixOf, isSuffixOf)
import Workbook.Check
import Workbook.Console
import DirtyDan

-- Enters these names and lets them talk for this many lines.
talks :: [String] -> Int -> Check
talks names n = checkIOMsg (unwords names ++ " talk in turn") $ do
  (_, out) <- withConsoleUpTo (n + length names + 10) (unlines (names ++ [""])) dan
  let said = take n (filter ("dreckige Dan" `isInfixOf`) (lines out))
      expected = zipWith (++) (cycle names) (": Ich bin der dreckige Dan!" : repeat ": Nein, ich bin der dreckige Dan!")
      ok = length said == n && and (zipWith (flip isSuffixOf) said expected)
  pure $
    if ok
      then Nothing
      else Just ("the dialogue should begin with\n" ++ unlines (take n expected) ++ "but it printed:\n" ++ unlines (take (n + length names + 1) (lines out)) ++ "…")

main :: IO ()
main = runChecks
  [ talks ["Bob", "Patrick"] 5
  , talks ["Anna", "Ben", "Clara"] 7
  , talks ["Dan"] 3
  ]
