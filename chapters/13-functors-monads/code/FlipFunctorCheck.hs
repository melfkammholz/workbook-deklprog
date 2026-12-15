import Workbook.Check
import FlipFunctor

type E = Either Int Int
type P = (Int, Int)

main :: IO ()
main = runChecks
  [ eq "bimap on Left"                  (bimap length not (Left "abc" :: Either String Bool)) (Left 3)
  , eq "bimap on Right"                 (bimap length not (Right True :: Either String Bool)) (Right False)
  , eq "bimap on a pair"                (bimap length not ("abc", True)) (3, False)
  , eq "first on Left"                  (first length (Left "abc" :: Either String Bool)) (Left 3)
  , eq "first on Right"                 (first length (Right True :: Either String Bool)) (Right True)
  , eq "first on a pair"                (first length ("abc", True)) (3, True)
  , prop "second = fmap for Either"     $ \(Fun _ (f :: Int -> Int)) (x :: E) -> second f x == fmap f x
  , prop "second = fmap for pairs"      $ \(Fun _ (f :: Int -> Int)) (x :: P) -> second f x == fmap f x
  , eq "fmap on Flip (Left x)"          (fmap length (Flip (Left "abc" :: Either String Bool))) (Flip (Left 3))
  , eq "fmap on Flip (Right y)"         (fmap length (Flip (Right True :: Either String Bool))) (Flip (Right True))
  , eq "fmap on a flipped pair"         (fmap length (Flip ("abc", True))) (Flip (3, True))
  , prop "fmap id = id"                 $ \(x :: E) -> fmap id (Flip x) == Flip x
  , prop "fmap f . fmap g = fmap (f . g)" $ \(Fun _ (f :: Int -> Int)) (Fun _ (g :: Int -> Int)) (x :: E) ->
      (fmap f . fmap g) (Flip x) == fmap (f . g) (Flip x)
  , eq "bimap on Flip (Left x)"         (bimap not length (Flip (Left "abc" :: Either String Bool))) (Flip (Left 3))
  , eq "bimap on Flip (Right y)"        (bimap not length (Flip (Right True :: Either String Bool))) (Flip (Right False))
  , eq "bimap on a flipped pair"        (bimap not length (Flip ("abc", True))) (Flip (3, False))
  , prop "second = fmap for Flip"       $ \(Fun _ (f :: Int -> Int)) (x :: E) ->
      second f (Flip x) == fmap f (Flip x)
  ]
