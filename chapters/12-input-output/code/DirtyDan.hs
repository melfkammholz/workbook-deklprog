module DirtyDan where

import Control.Concurrent (threadDelay)

dan :: IO ()
#ifdef TEMPLATE
dan = undefined
#else
dan = do
  names <- readNames
  talk names (cycle names) "Ich bin der dreckige Dan!"
  where
    talk names (n : ns) line = do
      putStrLn (n ++ ": " ++ line)
      threadDelay 1000000
      talk names ns "Nein, ich bin der dreckige Dan!"
    talk _ [] _ = return ()

-- | Reads names up to the first empty line.
readNames :: IO [String]
readNames = do
  name <- getLine
  if null name
    then return []
    else do
      names <- readNames
      return (name : names)
#endif
