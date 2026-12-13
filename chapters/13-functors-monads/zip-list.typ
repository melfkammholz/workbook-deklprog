Gegeben sei der Datentyp
#align(center)[
  `newtype ZipList a = ZipList { getZipList :: [a] }`.
]
Das Ziel ist es, `ZipList` als $n$-stellige Generalisierung von
`zipWith` zu verwenden:
#align(center)[`f <$> ZipList xs1 <*> ... <*> ZipList xsN`]

- Implementiere eine `Functor`-Instanz für `ZipList`.
- Bevor du eine `Applicative`-Instanz für `ZipList`
  implementierst, überlege, warum
  ```haskell
  pure :: a -> ZipList a
  pure x = ZipList [x]
  ```
  keine gültige Definition ist. Welche Gesetze wären verletzt und warum, würde
  man `pure` so definieren?
- Implementiere eine `Applicative`-Instanz für `ZipList`.

#remark[
  Das Umwickeln eines Typs mit `newtype`, für den wir bereits
  Typklasseninstanzen haben, ist ein gängiger Trick, um alternative Instanzen
  für diese Typklassen bereitzustellen.

  `ZipList` hat keine Monaden-Instanz.
]

#hint[
  Das Identitätsgesetz wäre verletzt, wenn man `pure` wie gegeben
  definieren würde. Betrachte folgendes Gegenbeispiel.
  #align(center)[
    ```haskell
       pure id      <*> ZipList [1, 2]
    == ZipList [id] <*> ZipList [1, 2]
    == ZipList [1]
    /= ZipList [1, 2]
    ```
  ]
  Es muss also dafür gesorgt werden, dass es genügend `id`s in der linken
  `ZipList` gibt.
]

#sample[
  *`Functor`-Instanz*

  `fmap` wendet die Funktion mit `map` auf jedes Element der eingewickelten
  Liste an:
  ```hs
  instance Functor ZipList where
    fmap f (ZipList xs) = ZipList (map f xs)
  ```

  *Warum nicht `pure x = ZipList [x]`?*

  `(<*>)` verbindet Funktionen und Argumente positionsweise: die erste
  Funktion mit dem ersten Argument, die zweite mit dem zweiten und so weiter.
  Ist eine der beiden Listen zu Ende, gibt es keine Paare mehr, und das
  Ergebnis endet dort. `pure f = ZipList [f]` liefert aber nur für die erste
  Position eine Funktion. Deshalb schneidet `pure f <*> v` die Liste in `v`
  nach dem ersten Element ab. Damit sind zwei Gesetze verletzt:

  - Identität: `pure id <*> ZipList [1, 2]` ergibt `ZipList [1]`, nicht
    `ZipList [1, 2]`.
  - Komposition: Für `u = ZipList [(+ 1), (+ 2)]`, `v = ZipList [(* 2), (* 3)]`
    und `w = ZipList [1, 2]` ergibt `pure (.) <*> u <*> v <*> w` die Liste
    `ZipList [3]`, aber `u <*> (v <*> w)` ergibt `ZipList [3, 8]`.

  Homomorphismus und Interchange gelten dagegen: Auf beiden Seiten steht
  höchstens ein Element. Damit `pure` nichts abschneidet, muss `pure x` an
  jeder Position ein `x` liefern, egal wie lang die andere Liste ist, also
  unendlich viele: `repeat x`.

  *`Applicative`-Instanz*

  `pure x` liefert `x` an jeder Position, `(<*>)` verbindet Funktionen und
  Argumente positionsweise mit `zipWith ($)`:
  ```hs
  instance Applicative ZipList where
    pure x = ZipList (repeat x)
    ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)
  ```
]
