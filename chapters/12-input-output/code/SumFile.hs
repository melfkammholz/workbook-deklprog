module SumFile where

sumFile :: FilePath -> IO Int
#ifdef TEMPLATE
sumFile path = undefined
#else
sumFile path = do
  text <- readFile path
  return (sum (map read (lines text)))
#endif
