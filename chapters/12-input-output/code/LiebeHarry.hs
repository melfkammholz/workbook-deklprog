module LiebeHarry where

-- | Reads the input word by word and prints how many times "Liebe" and
-- "Harry" alternate in it.
liebeHarry :: IO ()
#ifdef TEMPLATE
liebeHarry = undefined
#else
liebeHarry = do
  input <- getContents
  print (alternations (words input))

-- | Counts the words of a longest alternating subsequence of "Liebe" and "Harry",
-- starting with "Liebe".
alternations :: [String] -> Int
alternations = go "Liebe"
  where
    go _ [] = 0
    go next (w : ws)
      | w == next = 1 + go (other next) ws
      | otherwise = go next ws
    other "Liebe" = "Harry"
    other _ = "Liebe"
#endif
