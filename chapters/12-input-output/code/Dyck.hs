module Dyck where

import System.IO (isEOF)

-- | Reads the input character by character and prints "DYCK!" whenever the
-- input read so far is a (non-empty) Dyck word.
dyck :: IO ()
#ifdef TEMPLATE
dyck = undefined
#else
dyck = go 0
  where
    -- k: how many brackets are open.
    go :: Int -> IO ()
    go k = do
      end <- isEOF
      if end
        then return ()
        else do
          c <- getChar
          case c of
            '(' -> go (k + 1)
            ')' -> do
              if k == 1 then putStrLn "DYCK!" else return ()
              go (k - 1)
            _ -> go k
#endif
