import Data.List (isInfixOf)
import System.Random (mkStdGen, setStdGen)
import Workbook.Check hiding (shuffle)
import Workbook.Console
import BlackJack
import Cards

-- Plays with a fixed deck, the one shuffle gives with this seed: the result
-- (Nothing if it kept asking), the session and the deck.
playWith :: Int -> String -> IO (Maybe (), String, Deck)
playWith seed input = do
  setStdGen (mkStdGen seed)
  deck <- shuffle fullDeck
  setStdGen (mkStdGen seed)
  (r, session) <- transcript input blackJack
  pure (r, session, deck)

count :: String -> String -> Int
count s = length . filter (s `isInfixOf`) . lines

has :: String -> String -> Bool
has l session = l `elem` lines session

-- Plays with this input and checks the session: the expectations that fail
-- become the message, with the session.
game :: String -> Int -> String -> (Deck -> String -> [(Bool, String)]) -> Check
game name seed input expect = checkIOMsg name $ do
  (r, session, deck) <- playWith seed input
  let failed = [why | (ok, why) <- (r == Just (), "the game should end after the input") : expect deck session, not ok]
  pure $
    if null failed
      then Nothing
      else Just ("input " ++ show input ++ ":\n" ++ unlines (map ("- " ++) failed) ++ "Session:\n" ++ session)

line :: String -> String -> (Bool, String)
line l session = (has l session, "expected the line " ++ show l)

-- Draws k cards, answering y, then n, then does not play again.
drawn :: String -> Int -> Int -> Check
drawn name seed k = game name seed (concat (replicate k "y\n") ++ "n\nn\n") $ \deck session ->
  let hand = take k deck
      bank = playBank (drop k deck)
   in [ line ("Your current score: " ++ show (getValue hand)) session
      , line ("The bank's score: " ++ show (getValue bank)) session
      , line ("The " ++ show (winner hand bank) ++ " won.") session
      ]

-- Answering y every time: no more questions once the hand has 21 or more.
stopsAt21 :: Int -> Check
stopsAt21 seed = checkIOMsg ("no more cards at 21 or more (deck " ++ show seed ++ ")") $ do
  (_, _, deck) <- playWith seed ""
  let k = head [n | n <- [0 ..], gameOver (take n deck)]
      input = concat (replicate k "y\n") ++ "n\n"
  (r, session, _) <- playWith seed input
  let asked = count "Draw another card?" session
  pure $
    if r == Just () && asked == k
      then Nothing
      else Just ("input " ++ show input ++ ": the hand has " ++ show (getValue (take k deck))
        ++ " after " ++ show k ++ " cards, so there should be " ++ show k ++ " questions, not " ++ show asked
        ++ ".\nSession:\n" ++ session)

main :: IO ()
main = runChecks
  [ game "stand at once" 1 "n\nn\n" $ \_ session ->
      [ line "Welcome to Black Jack!" session
      , line "Your current score: 0" session
      , (count "Play again?" session == 1, "expected one question \"Play again?\"")
      ]
  , drawn "draw one card" 2 1
  , drawn "draw two cards" 3 2
  , stopsAt21 4
  , stopsAt21 5
  , game "play again" 9 "n\ny\nn\nn\n" $ \_ session ->
      [(count "Welcome to Black Jack!" session == 2, "expected a second game")]
  ]
