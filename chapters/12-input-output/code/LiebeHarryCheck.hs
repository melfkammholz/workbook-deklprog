import Data.Char (isDigit)
import Workbook.Check
import Workbook.Console
import LiebeHarry

-- Runs liebeHarry on this input: passes if the last number it prints is the
-- expected one.
counts :: String -> Int -> Check
counts input expected = checkIOMsg ("liebeHarry on " ++ show input ++ " prints " ++ show expected) $ do
  (r, out) <- withConsole input liebeHarry
  let numbers = words (map (\c -> if isDigit c then c else ' ') out)
  pure $ case (r, numbers) of
    (Nothing, _) -> Just ("it read more input than there was. It printed:\n" ++ out)
    (_, []) -> Just ("it printed no number. It printed:\n" ++ out)
    (_, ns) | last ns == show expected -> Nothing
    _ -> Just ("it printed:\n" ++ out)

main :: IO ()
main = runChecks
  [ counts "Liebe Harry Liebe Liebe Voldemort\n" 3
  , counts "Liebe Harry\nLiebe\nHarry\n" 4
  , counts "Liebe Liebe Liebe\n" 1
  , counts "Voldemort Dumbledore\n" 0
  , counts "" 0
  , counts "Liebe Ron Hermine Harry Harry Liebe\n" 3
  , counts "Harry Liebe Harry\n" 2
  , counts "Harry Harry\n" 0
  ]
