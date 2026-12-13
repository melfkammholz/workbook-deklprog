module Positive where

import Test.QuickCheck hiding (Positive (..))

#ifdef TEMPLATE
-- Define Positive and its Arbitrary instance here.
#else
newtype Positive a = Positive { getPositive :: a }
  deriving Show

instance (Arbitrary a, Num a, Ord a) => Arbitrary (Positive a) where
  arbitrary = fmap Positive (fmap abs arbitrary `suchThat` (> 0))

prop_prop :: Positive Int -> Property
prop_prop (Positive k) = k > 0 ==> True
#endif
