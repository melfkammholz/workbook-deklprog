`Functor`, `Applicative` und `Monad` bauen aufeinander auf: Jede Monade ist ein Applicative, und jedes Applicative ist
ein Funktor.

#table(
  columns: 2,
  table.header([Klasse], [Methoden]),
  [`Functor`], [`fmap`],
  [`Applicative`], [`pure`, `(<*>)`],
  [`Monad`], [`return`, `(>>=)`],
)

= Drei Arten, Funktionen anzuwenden

Was ändert sich an der Funktionsanwendung, wenn die Werte in einer Struktur `f` stecken? Schreibe die Typen
untereinander:

```haskell
($)   ::    (a ->   b) ->   a ->   b
(<$>) ::    (a ->   b) -> f a -> f b
(<*>) ::  f (a ->   b) -> f a -> f b
(=<<) ::    (a -> f b) -> f a -> f b
```

Das Argument steckt in den unteren drei Zeilen immer in der Struktur, das Ergebnis ebenso. Unterschiedlich ist nur die
Funktion:

- `(<$>)`: Die Funktion ist „normal“. Sie kennt die Struktur nicht und kann sie nicht ändern.
- `(<*>)`: Die Funktion steckt _selbst_ in der Struktur, etwa weil sie schon teilweise auf ein Argument in der
  Struktur angewendet wurde (siehe #xref("applicative-anwendung")).
- `(=<<)`: Die Funktion _erzeugt_ eine neue Struktur. Sie kann also abhängig vom Wert entscheiden, wie es weitergeht. Wichtig ist, dass das Ergebnis wieder in einer Struktur liegt.

`(=<<)` ist `(>>=)` mit vertauschten Argumenten: `f =<< mx = mx >>= f`. In dieser Reihenfolge sieht man die
Ähnlichkeit zu `($)` am besten.

#quiz(
  [Gegeben ist `safeRecip :: Double -> Maybe Double`, das bei `0` `Nothing` liefert. Wie wendest du es auf `Just 4`
    an, sodass ein `Maybe Double` herauskommt?],
  choice[`safeRecip <$> Just 4`][Das kompiliert, liefert aber `Just (Just 0.25)` vom Typ `Maybe (Maybe Double)`:
    `(<$>)` packt das Ergebnis noch einmal ein.],
  choice[`Just safeRecip <*> Just 4`][Auch hier steckt das `Maybe` des Ergebnisses noch einmal im `Just`.],
  choice(correct: true)[`safeRecip =<< Just 4`][Genau. `safeRecip` erzeugt selbst die Struktur, `(=<<)` packt sie
    nicht noch einmal ein.],
)

#quiz(
  [Mit welchem Operator setzt du die Lücke in `Just (+ 1) □ Just 2` sinnvoll, sodass `Just 3` herauskommt?],
  choice[`(<$>)`][Links muss dann eine gewöhnliche Funktion stehen, hier steckt sie aber in einem `Just`.],
  choice(correct: true)[`(<*>)`][Genau. Funktion und Argument stecken beide in der Struktur.],
  choice[`(=<<)`][`(=<<)` erwartet links eine Funktion `a -> Maybe b`, kein `Maybe`.],
)
