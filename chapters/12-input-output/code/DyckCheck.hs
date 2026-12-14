import Data.List (isInfixOf)
import Workbook.Check
import Workbook.Console
import Dyck

-- Runs dyck on this input: passes if it prints DYCK! this often.
says :: String -> Int -> Check
says input times = checkIOMsg ("dyck on " ++ show input ++ " says DYCK! " ++ show times ++ " time(s)") $ do
  (_, out) <- withConsole input dyck
  let n = length (filter ("DYCK!" `isInfixOf`) (lines out))
  pure $
    if n == times
      then Nothing
      else Just ("it said DYCK! " ++ show n ++ " time(s). " ++ if null out then "It printed nothing." else "It printed:\n" ++ out)

main :: IO ()
main = runChecks
  [ says "()" 1
  , says "(())()" 2
  , says "()()()" 3
  , says "((()))" 1
  , says "(()(()))(())\n" 2
  , says "" 0
  ]
