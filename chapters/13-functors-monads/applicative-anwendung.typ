Mit `fmap` wenden wir eine Funktion auf einen Wert in einer Struktur an. Was passiert bei einer Funktion mit zwei
Argumenten, etwa `(+)`?

```haskell
(+) <$> Just 1   -- Just (1 +)  ::  Maybe (Int -> Int)
```

Nach dem ersten Argument steckt die teilweise angewandte Funktion `(1 +)` selbst im `Just`. Für das zweite Argument
bräuchten wir eine Funktion `Int -> Int`, haben aber eine `Maybe (Int -> Int)`. Deshalb scheitert

```haskell
((+) <$> Just 1) <$> Just 2   -- Typfehler
```

Wir brauchen eine Variante von `(<$>)`, bei der auch links eine Funktion _in der Struktur_ stehen darf.

= Die Klasse `Applicative`

```haskell
class Functor f => Applicative f where
  pure  :: a -> f a
  (<*>) :: f (a -> b) -> f a -> f b
```

Vergleiche die Typen von `fmap` und `(<*>)`:

```haskell
fmap  ::   (a -> b) -> f a -> f b
(<*>) :: f (a -> b) -> f a -> f b
```

Der einzige Unterschied: Bei `(<*>)` steckt die Funktion schon in der Struktur. Ist sie das noch nicht, packen wir sie
mit `pure :: a -> f a` hinein.

= Beliebig viele Argumente

Stell dir für `b` im Typ von `(<*>)` selbst einen Funktionstyp `c -> d` vor. Dann liefert `(<*>)` wieder eine Funktion
in der Struktur, und wir können mit einem weiteren `(<*>)` das nächste Argument übergeben:

```haskell
pure (+) <*> Just 1 <*> Just 2   -- Just 3
pure (+) <*> Just 1 <*> Nothing  -- Nothing
```

`(<*>)` ist linksassoziativ, also steht dort `(pure (+) <*> Just 1) <*> Just 2`. So geht es mit jeder Anzahl von
Argumenten weiter: `pure f <*> x <*> y <*> z`.

`(<$>)` und `(<*>)` hängen so zusammen:

#align(center)[`f <$> x = pure f <*> x`]

Darum schreibt man meistens den Anfang mit `(<$>)` und den Rest mit `(<*>)`:

```haskell
(+) <$> Just 1 <*> Just 2     -- Just 3
(+) <$> [1, 2] <*> [10, 20]   -- [11, 21, 12, 22]
```

Bei Listen werden alle Kombinationen gebildet, bei `Maybe` reicht ein `Nothing`, damit das Ergebnis `Nothing` ist. Was
genau passiert, legt jeweils die `Applicative`-Instanz fest.

#quiz(
  [Was ergibt `max <$> Just 3 <*> Just 7`?],
  choice(correct: true)[`Just 7`][Genau. `max <$> Just 3` ist `Just (max 3)`, und `<*>` wendet das auf die `7` an.],
  choice[`Just (max 3 7)`][Das ist derselbe Wert, nur noch nicht ausgerechnet. Welche Zahl kommt heraus?],
  choice[Ein Typfehler][Mit `(<$>)` hätten wir einen Typfehler bekommen. `(<*>)` erlaubt genau die Funktion in der
    Struktur.],
)

#quiz(
  [Welchen Typ hat `(,) <$> getLine <*> getLine`?],
  choice[`(String, String)`][Das Ergebnis steckt in `IO`: Es ist eine Aktion, die erst beim Ausführen zwei Zeilen liest.],
  choice(correct: true)[`IO (String, String)`][Genau. Die Aktion liest zwei Zeilen und liefert sie als Paar.],
  choice[`IO String -> IO String -> IO (String, String)`][Das wäre der Typ ohne die beiden Argumente. Hier sind sie
    schon übergeben.],
)
