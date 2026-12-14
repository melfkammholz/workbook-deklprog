module BlackJack where

import Cards

-- | Asks a yes/no question until the answer starts with 'y' or 'n'.
yesNoQuestion :: String -> IO Bool
#ifdef TEMPLATE yes-no-question
yesNoQuestion question = undefined
#else
yesNoQuestion question = do
  putStrLn (question ++ " (y)es | (n)o")
  answer <- getLine
  case answer of
    'y' : _ -> return True
    'n' : _ -> return False
    _ -> yesNoQuestion question
#endif

-- | The same as yesNoQuestion, written with (>>=) and (>>) instead of do.
yesNoQuestion' :: String -> IO Bool
#ifdef TEMPLATE yes-no-question
yesNoQuestion' question = undefined
#else
yesNoQuestion' question =
  putStrLn (question ++ " (y)es | (n)o")
    >> getLine
    >>= \answer -> case answer of
      'y' : _ -> return True
      'n' : _ -> return False
      _ -> yesNoQuestion' question
#endif

blackJack :: IO ()
#ifdef TEMPLATE black-jack
blackJack = undefined
#else
blackJack = do
  putStrLn "Welcome to Black Jack!"
  loop =<< newGame

newGame :: IO (Deck, Hand)
newGame = do
  deck <- shuffle fullDeck
  return (deck, [])

-- | One round: show the hand, then draw or stop.
loop :: (Deck, Hand) -> IO ()
loop state@(_, player) = do
  putStrLn ("Your current hand: " ++ pretty player)
  putStrLn ("Your current score: " ++ show (getValue player))
  if gameOver player
    then endGame state
    else do
      yes <- yesNoQuestion "Draw another card?"
      if yes
        then loop (uncurry draw state)
        else endGame state

-- | The bank plays with the rest of the deck, then a new game may start.
endGame :: (Deck, Hand) -> IO ()
endGame (deck, player) = do
  let bank = playBank deck
  putStrLn ("The bank's hand: " ++ pretty bank)
  putStrLn ("The bank's score: " ++ show (getValue bank))
  putStrLn ("The " ++ show (winner player bank) ++ " won.")
  again <- yesNoQuestion "Play again?"
  if again then blackJack else return ()
#endif
