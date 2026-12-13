import Workbook.Check
import Translate

-- Small numbers keep f5's inner list [1..x] short.
smallInts :: Gen [Int]
smallInts = listOf (choose (-20, 20))

main :: IO ()
main = runChecks
  [ eq "f1 [3, -1, 0, 2] = [6, 4]"          (f1 [3, -1, 0, 2]) [6, 4]
  , prop "f1 xs = f1LC xs"                   $ \xs -> f1 xs == f1LC xs
  , eq "f2 [1, 2] [10, 20] = [11, 21, 12, 22]" (f2 [1, 2] [10, 20]) [11, 21, 12, 22]
  , prop "f2 xs ys = f2LC xs ys"             $ \xs ys -> f2 xs ys == f2LC xs ys
  , eq "f3 [1, 3] [2, 3] = [(1, 2), (1, 3)]" (f3 [1, 3] [2, 3]) [(1, 2), (1, 3)]
  , prop "f3 xs ys = f3LC xs ys"             $ \xs ys -> f3 xs ys == f3LC xs ys
  , eq "f4 [[1, 2], [2, 3, 4], [6, 7, 8, 9]] = [2, 4, 6, 8]"
                                             (f4 [[1, 2], [2, 3, 4], [6, 7, 8, 9]]) [2, 4, 6, 8]
  , prop "f4 xss = f4LC xss"                 $ \xss -> f4 xss == f4LC xss
  , eq "f5 [3] = [(3, 1), (3, 3)]"           (f5 [3]) [(3, 1), (3, 3)]
  , prop "f5 xs = f5LC xs"                   $ forAll smallInts $ \xs -> f5 xs == f5LC xs
  , eq "f6 [1, 3, 6, 7] = [(3, 9), (6, 36)]" (f6 [1, 3, 6, 7]) [(3, 9), (6, 36)]
  , prop "f6 xs = f6LC xs"                   $ \xs -> f6 xs == f6LC xs
  ]
