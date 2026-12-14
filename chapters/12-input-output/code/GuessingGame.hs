module GuessingGame where

game :: Read a => (a -> Ordering) -> IO ()
#ifdef TEMPLATE
game oracle = undefined
#else
game oracle = do
  putStrLn "Rate eine Zahl:"
  guess <- readLn
  case oracle guess of
    LT -> do
      putStrLn "Die gesuchte Zahl ist größer."
      game oracle
    GT -> do
      putStrLn "Die gesuchte Zahl ist kleiner."
      game oracle
    EQ -> putStrLn "Richtig!"
#endif
