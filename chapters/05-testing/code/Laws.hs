module Laws where

import Test.QuickCheck

prop_plusAssoc :: Int -> Int -> Int -> Bool
prop_plusAssoc a b c = (a + b) + c == a + (b + c)

#ifdef TEMPLATE
-- Write the remaining laws as properties here and check them with quickCheck.
#else
-- Fails: e.g. a = 1, b = 0.
prop_minusComm :: Int -> Int -> Bool
prop_minusComm a b = a - b == b - a

-- Holds: subtracting two numbers is the same as subtracting their difference with the sign flipped.
prop_minusCommFixed :: Int -> Int -> Bool
prop_minusCommFixed a b = a - b == negate (b - a)

-- Fails: e.g. c = 1.
prop_minusAssoc :: Int -> Int -> Int -> Bool
prop_minusAssoc a b c = (a - b) - c == a - (b - c)

-- Holds: subtracting b and then c is subtracting their sum.
prop_minusAssocFixed :: Int -> Int -> Int -> Bool
prop_minusAssocFixed a b c = (a - b) - c == a - (b + c)

-- Fails: Double rounds differently depending on the order of the additions.
prop_plusAssocDouble :: Double -> Double -> Double -> Bool
prop_plusAssocDouble a b c = (a + b) + c == a + (b + c)

-- Holds: equal up to a small relative error.
prop_plusAssocDoubleFixed :: Double -> Double -> Double -> Bool
prop_plusAssocDoubleFixed a b c = abs (l - r) <= 1e-9 * maximum [1, abs a, abs b, abs c]
  where
    l = (a + b) + c
    r = a + (b + c)

prop_appendAssoc :: [Int] -> [Int] -> [Int] -> Bool
prop_appendAssoc xs ys zs = (xs ++ ys) ++ zs == xs ++ (ys ++ zs)

-- Fails: e.g. xs = [0], ys = [1].
prop_reverseAppend :: [Int] -> [Int] -> Bool
prop_reverseAppend xs ys = reverse (xs ++ ys) == reverse xs ++ reverse ys

-- Holds: the order of the two parts swaps.
prop_reverseAppendFixed :: [Int] -> [Int] -> Bool
prop_reverseAppendFixed xs ys = reverse (xs ++ ys) == reverse ys ++ reverse xs

prop_maxAssoc :: Int -> Int -> Int -> Bool
prop_maxAssoc a b c = max (max a b) c == max a (max b c)
#endif
