module ZipList where

newtype ZipList a = ZipList { getZipList :: [a] }
  deriving Show

-- Implement the Functor and Applicative instances for ZipList here.
