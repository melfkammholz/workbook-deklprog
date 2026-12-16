module MonadZero where

class Monad m => MonadZero m where
  mzero :: m a

#ifdef TEMPLATE
-- First: guard for Maybe only.
guardMaybe :: Bool -> Maybe ()
guardMaybe = undefined

-- Then: the instances for Maybe and lists, and guard for every MonadZero.
instance MonadZero Maybe where
  mzero = undefined

instance MonadZero [] where
  mzero = undefined

guard :: MonadZero m => Bool -> m ()
guard = undefined
#else
guardMaybe :: Bool -> Maybe ()
guardMaybe False = Nothing
guardMaybe True  = Just ()

instance MonadZero Maybe where
  mzero = Nothing

instance MonadZero [] where
  mzero = []

guard :: MonadZero m => Bool -> m ()
guard False = mzero
guard True  = return ()
#endif

safeDiv :: (Integral a, MonadZero m) => a -> a -> m a
safeDiv a b = guard (b /= 0) >> return (a `div` b)
