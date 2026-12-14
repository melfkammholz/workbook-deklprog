module ReadInt where

readInt :: IO Int
#ifdef TEMPLATE
readInt = undefined
#else
-- getLine drops the newline, and read skips surrounding spaces.
readInt = do
  line <- getLine
  return (read line)
#endif
