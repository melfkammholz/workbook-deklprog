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
über Listen ohne Beweis verwenden; sie gelten auch für unendliche Listen.
+ `zipWith ($) (repeat f) xs = map f xs`
+ `zipWith ($) (zipWith ($) (map (.) fs) gs) xs = zipWith ($) fs (zipWith ($) gs xs)`
+ `map f (repeat x) = repeat (f x)`
+ `zipWith ($) fs (repeat y) = map ($ y) fs`

#sample[
  Jeder Wert vom Typ `ZipList a` hat die Form `ZipList xs`. Es reicht also,
  die Gesetze für Werte dieser Form zu zeigen. Die Gesetze sind Gleichungen
  zwischen Funktionen; wir zeigen sie, indem wir beide Seiten auf dasselbe
  Argument anwenden. Jede Zeile entsteht aus der vorigen durch genau einen
  Schritt; der Kommentar am Ende einer Zeile nennt den Schritt zur nächsten
  Zeile. Da `map` dem `fmap` für Listen entspricht, gelten die
  `Functor`-Gesetze für Listen: `map id = id` und
  `map f . map g = map (f . g)`.

  *Identitätsgesetz für Funktoren:* `fmap id = id`
  ```hs
    fmap id (ZipList xs)  -- Definition fmap
  = ZipList (map id xs)   -- Identitätsgesetz für Listen
  = ZipList (id xs)       -- Definition id
  = ZipList xs            -- Definition id
  = id (ZipList xs)
  ```

  *Kompositionsgesetz für Funktoren:* `fmap f . fmap g = fmap (f . g)`
  ```hs
    (fmap f . fmap g) (ZipList xs)  -- Definition (.)
  = fmap f (fmap g (ZipList xs))    -- Definition fmap
  = fmap f (ZipList (map g xs))     -- Definition fmap
  = ZipList (map f (map g xs))      -- Definition (.)
  = ZipList ((map f . map g) xs)    -- Kompositionsgesetz für Listen
  = ZipList (map (f . g) xs)        -- Definition fmap
  = fmap (f . g) (ZipList xs)
  ```

  Für die `Applicative`-Gesetze verwenden wir die vier Hilfsaussagen aus der
  Aufgabenstellung.

  *Identitätsgesetz:* `pure id <*> v = v`
  ```hs
    pure id <*> ZipList xs                -- Definition pure
  = ZipList (repeat id) <*> ZipList xs    -- Definition (<*>)
  = ZipList (zipWith ($) (repeat id) xs)  -- Hilfsaussage 1
  = ZipList (map id xs)                   -- Identitätsgesetz für Listen
  = ZipList (id xs)                       -- Definition id
  = ZipList xs
  ```

  *Kompositionsgesetz:* `pure (.) <*> u <*> v <*> w = u <*> (v <*> w)`

  `(<*>)` ist linksassoziativ: Links steht
  `((pure (.) <*> u) <*> v) <*> w`.
  ```hs
    pure (.) <*> ZipList fs <*> ZipList gs <*> ZipList xs                -- Definition pure
  = ZipList (repeat (.)) <*> ZipList fs <*> ZipList gs <*> ZipList xs    -- Definition (<*>)
  = ZipList (zipWith ($) (repeat (.)) fs) <*> ZipList gs <*> ZipList xs  -- Hilfsaussage 1
  = ZipList (map (.) fs) <*> ZipList gs <*> ZipList xs                   -- Definition (<*>)
  = ZipList (zipWith ($) (map (.) fs) gs) <*> ZipList xs                 -- Definition (<*>)
  = ZipList (zipWith ($) (zipWith ($) (map (.) fs) gs) xs)               -- Hilfsaussage 2
  = ZipList (zipWith ($) fs (zipWith ($) gs xs))                         -- Definition (<*>)
  = ZipList fs <*> ZipList (zipWith ($) gs xs)                           -- Definition (<*>)
  = ZipList fs <*> (ZipList gs <*> ZipList xs)
  ```

  *Homomorphismus:* `pure f <*> pure x = pure (f x)`
  ```hs
    pure f <*> pure x                            -- Definition pure
  = ZipList (repeat f) <*> pure x                -- Definition pure
  = ZipList (repeat f) <*> ZipList (repeat x)    -- Definition (<*>)
  = ZipList (zipWith ($) (repeat f) (repeat x))  -- Hilfsaussage 1
  = ZipList (map f (repeat x))                   -- Hilfsaussage 3
  = ZipList (repeat (f x))                       -- Definition pure
  = pure (f x)
  ```

  *Interchange:* `u <*> pure y = pure ($ y) <*> u`
  ```hs
    ZipList fs <*> pure y                    -- Definition pure
  = ZipList fs <*> ZipList (repeat y)        -- Definition (<*>)
  = ZipList (zipWith ($) fs (repeat y))      -- Hilfsaussage 4
  = ZipList (map ($ y) fs)                   -- Hilfsaussage 1
  = ZipList (zipWith ($) (repeat ($ y)) fs)  -- Definition (<*>)
  = ZipList (repeat ($ y)) <*> ZipList fs    -- Definition pure
  = pure ($ y) <*> ZipList fs
  ```
]
