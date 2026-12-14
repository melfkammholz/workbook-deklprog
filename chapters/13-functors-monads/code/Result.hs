module Result (Result (..)) where

data Result a = Failure String | Success a
  deriving (Eq, Show)

instance Functor Result where
#ifdef TEMPLATE
  fmap = undefined
#else
  fmap _ (Failure s) = Failure s
  fmap f (Success x) = Success (f x)
#endif

instance Applicative Result where
#ifdef TEMPLATE
  pure  = undefined
  (<*>) = undefined
#else
  pure = Success

  Failure s <*> _         = Failure s
  _         <*> Failure s = Failure s
  Success f <*> Success x = Success (f x)
#endif

instance Monad Result where
#ifdef TEMPLATE
  (>>=) = undefined
#else
  Failure s >>= _ = Failure s
  Success x >>= f = f x
#endif
