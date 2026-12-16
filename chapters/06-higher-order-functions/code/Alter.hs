module Alter where

alter :: Eq a => a -> (Maybe b -> Maybe b) -> [(a, b)] -> [(a, b)]
#ifdef TEMPLATE
alter = undefined
#else
alter k f [] = case f Nothing of
  Nothing -> []
  Just y  -> [(k, y)]
alter k f ((k', x) : kxs)
  | k == k'   = case f (Just x) of
      Nothing -> kxs
      Just y  -> (k, y) : kxs
  | otherwise = (k', x) : alter k f kxs
#endif

-- Store a value under a key, replacing the old value if there is one.
insert :: Eq a => a -> b -> [(a, b)] -> [(a, b)]
#ifdef TEMPLATE
insert = undefined
#else
insert k x = alter k (const (Just x))
#endif

-- Apply a function to the value of a key. Without the key, nothing changes.
update :: Eq a => a -> (b -> b) -> [(a, b)] -> [(a, b)]
#ifdef TEMPLATE
update = undefined
#else
update k f = alter k (fmap f)
#endif

-- Remove a key and its value. Without the key, nothing changes.
delete :: Eq a => a -> [(a, b)] -> [(a, b)]
#ifdef TEMPLATE
delete = undefined
#else
delete k = alter k (const Nothing)
#endif
