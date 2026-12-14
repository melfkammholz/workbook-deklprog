import Workbook.Check hiding (Result (..))
import Result

instance Arbitrary a => Arbitrary (Result a) where
  arbitrary = oneof [Failure <$> elements ["a", "b", "c"], Success <$> arbitrary]

type R = Result Int

main :: IO ()
main = runChecks
  [ eq "fmap on Success"                (fmap (+ 1) (Success 1 :: R)) (Success 2)
  , eq "fmap on Failure"                (fmap (+ 1) (Failure "e" :: R)) (Failure "e")
  , eq "pure"                           (pure 1 :: R) (Success 1)
  , eq "Success f <*> Success x"        (Success (+ 1) <*> (Success 1 :: R)) (Success 2)
  , eq "Failure <*> Success"            (Failure "f" <*> (Success 1 :: R) :: R) (Failure "f")
  , eq "Success <*> Failure"            (Success (+ 1) <*> (Failure "x" :: R)) (Failure "x")
  , eq "the first failure wins in <*>"  (Failure "f" <*> (Failure "x" :: R) :: R) (Failure "f")
  , eq "the first failure wins in >>="  (Failure "f" >>= \_ -> (Failure "g" :: R)) (Failure "f")
  , eq "return"                         (return 1 :: R) (Success 1)
  , eq "Success x >>= f"                (Success 2 >>= \x -> if x > 0 then Success (x * 2) else Failure "neg" :: R)
                                        (Success 4)
  , eq "f may fail"                     (Success (-2) >>= \x -> if x > 0 then Success (x * 2) else Failure "neg" :: R)
                                        (Failure "neg")
  , prop "fmap id = id"                 $ \(r :: R) -> fmap id r == r
  , prop "fmap f . fmap g = fmap (f . g)" $ \(Fun _ (f :: Int -> Int)) (Fun _ (g :: Int -> Int)) (r :: R) ->
      (fmap f . fmap g) r == (fmap (f . g) r :: Result Int)
  , prop "pure id <*> v = v"            $ \(v :: R) -> (pure id <*> v) == v
  , prop "pure f <*> pure x = pure (f x)" $ \(Fun _ f) (x :: Int) -> (pure f <*> pure x) == (pure (f x) :: R)
  , prop "u <*> pure y = pure ($ y) <*> u" $ \(u' :: Result (Fun Int Int)) (y :: Int) ->
      let u = applyFun <$> u' in (u <*> pure y) == (pure ($ y) <*> u :: R)
  , prop "return x >>= f = f x"         $ \(x :: Int) (Fun _ f) -> (return x >>= f) == (f x :: R)
  , prop "m >>= return = m"             $ \(m :: R) -> (m >>= return) == m
  , prop "(m >>= f) >>= g = m >>= (\\x -> f x >>= g)" $ \(m :: R) (Fun _ (f :: Int -> R)) (Fun _ (g :: Int -> R)) ->
      ((m >>= f) >>= g) == (m >>= (\x -> f x >>= g) :: R)
  , prop "fmap f m = m >>= return . f"  $ \(Fun _ f) (m :: R) -> fmap f m == (m >>= return . f :: R)
  , prop "mf <*> mx agrees with >>="    $ \(mf' :: Result (Fun Int Int)) (mx :: R) ->
      let mf = applyFun <$> mf' in (mf <*> mx) == (mf >>= \f -> mx >>= \x -> return (f x))
  ]
