Gegeben seien der Datentyp `ZipList` und seine Instanzen aus der Aufgabe
„`ZipList`“:
```haskell
newtype ZipList a = ZipList { getZipList :: [a] }

instance Functor ZipList where
  fmap f (ZipList xs) = ZipList (map f xs)

instance Applicative ZipList where
  pure x = ZipList (repeat x)
  ZipList fs <*> ZipList xs = ZipList (zipWith ($) fs xs)
```

Zeige, dass sowohl die `Functor`- als auch die `Applicative`-Instanz die
üblichen geforderten Gesetze erfüllen. Du darfst dabei die folgenden Aussagen
über Listen ohne Beweis verwenden; sie gelten auch für unendliche Listen. Links
steht jeweils der Name, mit dem du die Aussage im Beweis angibst.
- `Hilfsaussage 1`: `zipWith ($) (repeat f) xs = map f xs`
- `Hilfsaussage 2`: `zipWith ($) (zipWith ($) (map (.) fs) gs) xs = zipWith ($) fs (zipWith ($) gs xs)`
- `Hilfsaussage 3`: `map f (repeat x) = repeat (f x)`
- `Hilfsaussage 4`: `zipWith ($) fs (repeat y) = map ($ y) fs`
- `Identitätsgesetz für Listen`: `map id = id`
- `Kompositionsgesetz für Listen`: `map f . map g = map (f . g)`

Schreibe für jedes Gesetz eine Gleichungskette, einen Schritt pro Zeile. Der
Kommentar am Ende einer Zeile nennt den Schritt zur nächsten Zeile, zum
Beispiel so:
```haskell
(id . f) x   -- Definition (.)
= id (f x)   -- Definition id
= f x
```

Jeder Schritt verwendet genau eine Definition oder Aussage an genau einer
Stelle, von links nach rechts oder von rechts nach links. Alle Definitionen und
Aussagen stehen auch in `zip-list.eqt`.

#sample[
  Den vollständigen Beweis findest du in `zip-list.eq`.

  Jeder Wert vom Typ `ZipList a` hat die Form `ZipList xs`. Es reicht also,
  die Gesetze für Werte dieser Form zu zeigen. Die `Functor`-Gesetze sind
  Gleichungen zwischen Funktionen; wir zeigen sie, indem wir beide Seiten auf
  dasselbe Argument anwenden.

  Da `map` dem `fmap` für Listen entspricht, gelten die `Functor`-Gesetze für
  Listen: `map id = id` und `map f . map g = map (f . g)`. Auf sie führen wir
  die `Functor`-Gesetze für `ZipList` zurück. Für die `Applicative`-Gesetze
  verwenden wir außerdem die vier Hilfsaussagen aus der Aufgabenstellung.

  Beim Kompositionsgesetz `pure (.) <*> u <*> v <*> w = u <*> (v <*> w)` hilft
  es, die Klammern zu ergänzen: `(<*>)` ist linksassoziativ, links steht also
  `((pure (.) <*> u) <*> v) <*> w`.
]
