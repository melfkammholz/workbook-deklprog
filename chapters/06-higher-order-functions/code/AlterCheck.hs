{-# LANGUAGE ScopedTypeVariables #-}
import Data.Function (on)
import Data.List (nubBy, sort)
import Workbook.Check
import Alter

abc :: [(Char, Int)]
abc = [('a', 1), ('b', 2), ('c', 3)]

-- The order of the entries does not matter, so compare them sorted.
entries :: String -> [(Char, Int)] -> [(Char, Int)] -> Check
entries name actual expected = eq (name ++ " (in any order)") (sort actual) (sort expected)

-- Every key at most once.
unique :: [(Int, Int)] -> [(Int, Int)]
unique = nubBy ((==) `on` fst)

main :: IO ()
main = runChecks
  [ entries "alter adds a missing key"       (alter 'd' (const (Just 4)) abc) (('d', 4) : abc)
  , entries "alter changes a value"          (alter 'b' (fmap (* 10)) abc) [('a', 1), ('b', 20), ('c', 3)]
  , entries "alter deletes a key"            (alter 'b' (const Nothing) abc) [('a', 1), ('c', 3)]
  , entries "alter can leave a missing key out" (alter 'd' (const Nothing) abc) abc
  , entries "alter on the empty list"        (alter 'a' (const (Just 1)) []) [('a', 1)]
  , prop "lookup k (alter k f kxs) = f (lookup k kxs)" $ \k (Fn (f :: Maybe Int -> Maybe Int)) kxs ->
      let m = unique kxs in lookup k (alter k f m) === f (lookup k m)
  , prop "alter k leaves the other keys unchanged" $ \k (Fn (f :: Maybe Int -> Maybe Int)) kxs ->
      let others = sort . filter ((/= k) . fst)
          m = unique kxs
      in others (alter k f m) === others m
  , prop "alter k never stores k twice" $ \k (Fn (f :: Maybe Int -> Maybe Int)) kxs ->
      length (filter ((== k) . fst) (alter k f (unique kxs))) <= 1
  , entries "insert 'd' 4"                   (insert 'd' 4 abc) (('d', 4) : abc)
  , entries "insert 'a' 9 replaces the value" (insert 'a' 9 abc) [('a', 9), ('b', 2), ('c', 3)]
  , entries "update 'c' (+ 1)"               (update 'c' (+ 1) abc) [('a', 1), ('b', 2), ('c', 4)]
  , entries "update without the key"         (update 'd' (+ 1) abc) abc
  , entries "delete 'a'"                     (delete 'a' abc) [('b', 2), ('c', 3)]
  , entries "delete without the key"         (delete 'd' abc) abc
  ]
