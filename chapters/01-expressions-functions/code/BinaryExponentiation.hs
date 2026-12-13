module BinaryExponentiation (power) where

-- | @power x n@ computes x^n with O(log n) multiplications
-- by repeated squaring.
power :: Num a => a -> Integer -> a
#ifdef TEMPLATE
power x n = undefined
#else
power _ 0 = 1
power x 2 = x * x
power x n
  | even n    = power (power x (n `div` 2)) 2
  | otherwise = x * power (power x ((n - 1) `div` 2)) 2
#endif
