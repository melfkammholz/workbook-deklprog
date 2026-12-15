module FlipFunctor where

class Bifunctor p where
  bimap :: (a -> b) -> (c -> d) -> p a c -> p b d

instance Bifunctor Either where
#ifdef TEMPLATE
  bimap = undefined
#else
  bimap f _ (Left x)  = Left (f x)
  bimap _ g (Right y) = Right (g y)
#endif

instance Bifunctor (,) where
#ifdef TEMPLATE
  bimap = undefined
#else
  bimap f g (x, y) = (f x, g y)
#endif

-- Map over the first type parameter only.
first :: Bifunctor p => (a -> b) -> p a c -> p b c
#ifdef TEMPLATE
first = undefined
#else
first f = bimap f id
#endif

-- Map over the second type parameter only.
second :: Bifunctor p => (b -> c) -> p a b -> p a c
#ifdef TEMPLATE
second = undefined
#else
second = bimap id
#endif

-- Like p, but with its two type parameters swapped.
newtype Flip p a b = Flip (p b a)
  deriving (Eq, Show)

instance Bifunctor p => Functor (Flip p a) where
#ifdef TEMPLATE
  fmap = undefined
#else
  fmap f (Flip x) = Flip (first f x)
#endif

instance Bifunctor p => Bifunctor (Flip p) where
#ifdef TEMPLATE
  bimap = undefined
#else
  bimap f g (Flip x) = Flip (bimap g f x)
#endif
