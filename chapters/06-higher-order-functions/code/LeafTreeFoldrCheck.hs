{-# LANGUAGE ScopedTypeVariables #-}
import Prelude hiding (foldr)
import qualified Prelude as P
import Workbook.Check
import LeafTreeFoldr

-- Shows how the expression is bracketed.
brackets :: Tree Int -> String
brackets = foldr (\x s -> show x ++ " + " ++ inner s) "0"
  where
    inner "0" = "0"
    inner s   = "(" ++ s ++ ")"

left, right :: Tree Int
left  = (Leaf 1 :+: Leaf 2) :+: Leaf 3
right = Leaf 1 :+: (Leaf 2 :+: Leaf 3)

-- A tree of random shape with the given leaves, from left to right.
treeOf :: [Int] -> Gen (Tree Int)
treeOf [x] = pure (Leaf x)
treeOf xs  = do
  n <- choose (1, length xs - 1)
  let (ls, rs) = splitAt n xs
  (:+:) <$> treeOf ls <*> treeOf rs

main :: IO ()
main = runChecks
  [ eq "foldr (+) 0 (Leaf 5) = 5"                 (foldr (+) 0 (Leaf 5 :: Tree Int)) 5
  , eq "foldr (+) 0 ((Leaf 1 :+: Leaf 2) :+: Leaf 3) = 6" (foldr (+) 0 left) 6
  , eq "the brackets for (Leaf 1 :+: Leaf 2) :+: Leaf 3" (brackets left) "1 + (2 + (3 + 0))"
  , eq "the brackets for Leaf 1 :+: (Leaf 2 :+: Leaf 3)" (brackets right) "1 + (2 + (3 + 0))"
  , eq "foldr (:) [] lists the leaves in order"   (foldr (:) [] left) [1, 2, 3]
  , prop "foldr f e agrees with foldr on the list of leaves" $
      \(Fn2 (f :: Int -> Int -> Int)) e (NonEmpty xs) ->
        forAll (treeOf xs) $ \t -> foldr f e t === P.foldr f e xs
  ]
