module LeafTreeFoldr where

import Prelude hiding (foldr)

data Tree a = Leaf a | Tree a :+: Tree a
  deriving Show

foldr :: (a -> b -> b) -> b -> Tree a -> b
#ifdef TEMPLATE
foldr = undefined
#else
foldr f e (Leaf x)  = f x e
foldr f e (l :+: r) = foldr f (foldr f e r) l
#endif
