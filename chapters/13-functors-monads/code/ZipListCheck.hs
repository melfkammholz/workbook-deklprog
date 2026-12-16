{-# LANGUAGE ScopedTypeVariables #-}
import Workbook.Check
import ZipList

-- Compare only a prefix, as pure may give an infinite list.
prefix :: ZipList a -> [a]
prefix = take 20 . getZipList

funs :: [Fun Int Int] -> ZipList (Int -> Int)
funs = ZipList . map applyFun

main :: IO ()
main = runChecks
  [ eq "fmap (+ 1) (ZipList [1, 2, 3])"  (prefix (fmap (+ 1) (ZipList [1, 2, 3 :: Int]))) [2, 3, 4]
  , eq "ZipList [(+ 1), (* 2)] <*> ZipList [10, 20]"
      (prefix (ZipList [(+ 1), (* 2)] <*> ZipList [10, 20 :: Int])) [11, 40]
  , eq "(+) <$> ZipList [1, 2, 3] <*> ZipList [10, 20]"
      (prefix ((+) <$> ZipList [1, 2, 3] <*> ZipList [10, 20 :: Int])) [11, 22]
  , eq "(,,) <$> ZipList [1, 2] <*> ZipList \"ab\" <*> ZipList [True, False]"
      (prefix ((,,) <$> ZipList [1, 2 :: Int] <*> ZipList "ab" <*> ZipList [True, False]))
      [(1, 'a', True), (2, 'b', False)]
  , eq "pure id <*> ZipList [1, 2] = ZipList [1, 2]"
      (prefix (pure id <*> ZipList [1, 2 :: Int])) [1, 2]
  , prop "pure id <*> v = v"             $ \(xs :: [Int]) ->
      getZipList (pure id <*> ZipList xs) == xs
  , prop "pure (.) <*> u <*> v <*> w = u <*> (v <*> w)" $ \fs gs (xs :: [Int]) ->
      prefix (pure (.) <*> funs fs <*> funs gs <*> ZipList xs)
        == prefix (funs fs <*> (funs gs <*> ZipList xs))
  , prop "pure f <*> pure x = pure (f x)" $ \(Fn (f :: Int -> Int)) x ->
      prefix (pure f <*> pure x) == prefix (pure (f x))
  , prop "u <*> pure y = pure ($ y) <*> u" $ \fs (y :: Int) ->
      prefix (funs fs <*> pure y) == prefix (pure ($ y) <*> funs fs)
  ]
