import Data.List (intercalate, isInfixOf)
import Workbook.Check
import Workbook.Console
import GuessingGame

-- Plays against an oracle for this secret with these guesses: passes if the
-- hints say "größer"/"kleiner" in this order and the game ends at the right
-- guess, without reading the extra guess after it.
plays :: Int -> [Int] -> [String] -> Check
plays secret guesses hints = checkIOMsg name $ do
  let input = unlines (map show (guesses ++ [secret + 1000]))
  (r, session) <- transcript input (game (\g -> compare (g :: Int) secret))
  let said = [h | l <- lines session, h <- ["größer", "kleiner"], h `isInfixOf` l]
      problems =
        [ "the hints should be " ++ list hints ++ ", but they were " ++ list said | said /= hints ]
          ++ [ "it did not end at the right guess" | r == Nothing || show (secret + 1000) `isInfixOf` session ]
  pure $ if null problems then Nothing else Just (intercalate "; " problems ++ ". Session:\n" ++ session)
  where
    -- Like show, but with the umlauts as they are.
    list xs = "[" ++ intercalate ", " (map (\x -> "\"" ++ x ++ "\"") xs) ++ "]"
    name = "game with secret " ++ show secret ++ " and guesses " ++ show guesses

main :: IO ()
main = runChecks
  [ plays 42 [42] []
  , plays 42 [50, 20, 42] ["kleiner", "größer"]
  , plays 7 [1, 2, 3, 10, 8, 7] ["größer", "größer", "größer", "kleiner", "kleiner"]
  , plays (-5) [0, -5] ["kleiner"]
  ]
