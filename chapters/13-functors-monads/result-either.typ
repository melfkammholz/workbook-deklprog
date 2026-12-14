Überlege, ob statt `Result` aus #xref("result-instances") auch `Either String`, also der partiell applizierte
`Either`-Typkonstruktor, verwendet werden kann.

+ Wie hängen die Werte von `Result a` und `Either String a` zusammen?
+ Gibt es die Instanzen für `Either` schon? Für welchen Typkonstruktor genau?
+ Warum gibt es eine `Functor`-Instanz für `Either e`, aber keine für `Either`? Gib die Instanz für `Either e` an.
+ Was ergeben `fmap length (Left "Fehler")` und `fmap length (Right "Mahalo")`?

#hint[
  Welchen kind hat `Either`? Welchen kind erwartet `Functor` (siehe #xref("functor-kind"))?
]

#sample[
  + Die Konstruktoren entsprechen sich eins zu eins: `Failure s` ↔ `Left s` und `Success x` ↔ `Right x`. Die beiden
    Typen sind _isomorph_: Es gibt Funktionen `Result a -> Either String a` und zurück, die zusammen die Identität
    ergeben.
  + Ja, die Prelude enthält `Functor`-, `Applicative`- und `Monad`-Instanzen für `Either e`, für jeden Fehlertyp `e`,
    also auch für `e = String`. Sie verhalten sich wie die Instanzen für `Result`: Der erste `Left` gewinnt.
  + `Either :: Type -> Type -> Type`, aber `Functor` erwartet einen Typkonstruktor mit kind `Type -> Type`. Erst
    `Either e` hat den passenden kind:
    ```haskell
    instance Functor (Either e) where
      fmap _ (Left e)  = Left e
      fmap f (Right x) = Right (f x)
    ```
    Deshalb wirkt `fmap` immer nur auf den _letzten_ Typparameter.
  + ```haskell
    fmap length (Left "Fehler")  = Left "Fehler"
    fmap length (Right "Mahalo") = Right 6
    ```
    Im ersten Fall ist `"Fehler"` der Fehlerwert vom Typ `e`, an den `fmap` nicht herankommt.
]

#remark[
  Weil die Instanzen für `Either String` schon existieren, muss man sie nicht von Hand schreiben. Definiert man `Result`
  als `newtype` um `Either String`, kann GHC alle drei Instanzen mit der Spracherweiterung `DerivingVia` von
  `Either String` übernehmen:

  ```haskell
  {-# LANGUAGE DerivingVia #-}

  newtype Result a = Result (Either String a)
    deriving (Functor, Applicative, Monad) via (Either String)
  ```

  Mit dem `data`-Typ aus #xref("result-instances") geht das nicht: `via` verlangt, dass beide Typen zur Laufzeit gleich
  dargestellt werden, und das gilt nur für einen `newtype`. Für `data Result` lässt sich immerhin `Functor` mit
  `deriving Functor` herleiten (Erweiterung `DeriveFunctor`, in GHC2021 schon eingeschaltet), `Applicative` und
  `Monad` nicht.
]
