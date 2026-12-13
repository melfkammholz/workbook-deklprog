module Translate where

#ifdef TEMPLATE
-- For the list monad versions: import Control.Monad (guard)
#else
import Control.Monad (guard)
#endif

-- The original functions, with list comprehensions.

f1LC :: [Int] -> [Int]
f1LC xs = [x * 2 | x <- xs, x > 0]

f2LC :: [Int] -> [Int] -> [Int]
f2LC xs ys = [x + y | x <- xs, y <- ys]

f3LC :: [Int] -> [Int] -> [(Int, Int)]
f3LC xs ys = [(x, y) | x <- xs, y <- ys, x < y]

f4LC :: [[Int]] -> [Int]
f4LC xss = [x | xs <- xss, length xs > 2, x <- xs, even x]

f5LC :: [Int] -> [(Int, Int)]
f5LC xs = [(x, y) | x <- xs, y <- [1..x], even (x + y)]

f6LC :: [Int] -> [(Int, Int)]
f6LC xs = [(x, y) | x <- xs, let y = x * x, y `mod` 3 == 0]

-- Your translations, without list comprehensions. Once you know the list monad,
-- you can also write a second version with it (f1M, ...).

f1 :: [Int] -> [Int]
#ifdef TEMPLATE
f1 = undefined
#else
f1 xs = map (* 2) (filter (> 0) xs)

f1M :: [Int] -> [Int]
f1M xs = do
  x <- xs
  guard (x > 0)
  return (x * 2)
#endif

f2 :: [Int] -> [Int] -> [Int]
#ifdef TEMPLATE
f2 = undefined
#else
f2 xs ys = concatMap (\x -> map (x +) ys) xs

f2M :: [Int] -> [Int] -> [Int]
f2M xs ys = do
  x <- xs
  y <- ys
  return (x + y)
#endif

f3 :: [Int] -> [Int] -> [(Int, Int)]
#ifdef TEMPLATE
f3 = undefined
#else
f3 xs ys = filter (uncurry (<)) (concatMap (\x -> map (\y -> (x, y)) ys) xs)

f3M :: [Int] -> [Int] -> [(Int, Int)]
f3M xs ys = do
  x <- xs
  y <- ys
  guard (x < y)
  return (x, y)
#endif

f4 :: [[Int]] -> [Int]
#ifdef TEMPLATE
f4 = undefined
#else
f4 xss = concatMap (filter even) (filter (\xs -> length xs > 2) xss)

f4M :: [[Int]] -> [Int]
f4M xss = do
  xs <- xss
  guard (length xs > 2)
  x <- xs
  guard (even x)
  return x
#endif

f5 :: [Int] -> [(Int, Int)]
#ifdef TEMPLATE
f5 = undefined
#else
f5 xs = filter (even . uncurry (+)) (concatMap (\x -> map (\y -> (x, y)) [1..x]) xs)

f5M :: [Int] -> [(Int, Int)]
f5M xs = do
  x <- xs
  y <- [1..x]
  guard (even (x + y))
  return (x, y)
#endif

f6 :: [Int] -> [(Int, Int)]
#ifdef TEMPLATE
f6 = undefined
#else
f6 xs = filter (\(_, y) -> y `mod` 3 == 0) (map (\x -> (x, x * x)) xs)

f6M :: [Int] -> [(Int, Int)]
f6M xs = do
  x <- xs
  let y = x * x
  guard (y `mod` 3 == 0)
  return (x, y)
#endif
