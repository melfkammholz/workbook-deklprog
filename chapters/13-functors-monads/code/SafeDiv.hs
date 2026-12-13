module SafeDiv where

#ifndef TEMPLATE
import Control.Monad (guard)
#endif

safeDiv :: Int -> Int -> Maybe Int
#ifdef TEMPLATE
safeDiv x y = Just (div x) <*> Just y
#else
safeDiv x y = pure (div x) <*> if y == 0 then Nothing else pure y

-- Or, with guard:
safeDiv' :: Int -> Int -> Maybe Int
safeDiv' x y = pure (div x) <*> (guard (y /= 0) *> pure y)
#endif
