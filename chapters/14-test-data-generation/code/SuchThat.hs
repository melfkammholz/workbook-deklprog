module SuchThat where

import Test.QuickCheck hiding (suchThat)

suchThat :: Gen a -> (a -> Bool) -> Gen a
#ifdef TEMPLATE
suchThat = undefined
#else
suchThat g p = g >>= \x -> if p x
                             then return x
                             else g `suchThat` p
#endif
