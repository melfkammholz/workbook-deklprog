module ZipList where

newtype ZipList a = ZipList { getZipList :: [a] }
  deriving Show

instance Functor ZipList where
#ifdef TEMPLATE
  fmap = undefined
#else
  fmap f (ZipList xs) = ZipList (map f xs)
#endif

instance Applicative ZipList where
#ifdef TEMPLATE
  pure = undefined
  (<*>) = undefined
#else
  pure x = ZipList (repeat x)
  ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)
#endif
