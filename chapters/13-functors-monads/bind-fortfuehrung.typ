Funktoren und Applicatives wenden Funktionen auf Werte in Strukturen an. Was fehlt, ist eine Möglichkeit, Berechnungen
_nacheinander_ auszuführen, wobei die zweite vom Ergebnis der ersten abhängt. Wie können zum Beispiel I/O-Aktionen in
einer reinen Programmiersprache hintereinander ausgeführt werden? Dafür gibt es Monaden.

```haskell
class Applicative m => Monad m where
  return :: a -> m a
  (>>=)  :: m a -> (a -> m b) -> m b
```

= Berechnungen fortführen

Lies den Typ von `(>>=)` („bind“) so: Eine Berechnung `m a` wird mit einer Funktion `a -> m b` fortgeführt. Die
Funktion bekommt das Ergebnis vom Typ `a` der vorherigen Berechnung und liefert die nächste Berechnung vom Typ `m b`.

#align(center)[`mx >>= \x -> f x` #h(2em) „Erst `mx`, dann `f` mit `x`.“]

```haskell
getLine >>= \s -> putStrLn (reverse s)        -- erst lesen, dann rückwärts ausgeben
Just 3  >>= \x -> if x > 0 then Just (2 * x) else Nothing   -- Just 6
Nothing >>= \x -> if x > 0 then Just (2 * x) else Nothing   -- Nothing
[1, 2, 3] >>= \x -> [x, 10 * x]               -- [1, 10, 2, 20, 3, 30]
```

Was „erst, dann“ bedeutet, legt die Instanz fest: Bei `IO` ist es die zeitliche Reihenfolge, bei `Maybe` bricht ein
`Nothing` alles Weitere ab, bei Listen wird für jedes Element weitergerechnet.

Interessiert uns das Ergebnis der ersten Berechnung nicht, nehmen wir `(>>)`:

```haskell
(>>) :: m a -> m b -> m b
mx >> my = mx >>= \_ -> my

putStr "Hallo, " >> putStrLn "Welt!"
```

= Mehrere Schritte

Fortführungen lassen sich aneinanderhängen. Mit `mx :: m a`, `f :: a -> m b` und `g :: b -> m c` ist

#align(center)[`(mx >>= \x -> f x) >>= \y -> g y  ::  m c`]

Erst läuft `mx` und liefert ein `x`, dann läuft `f x` und liefert ein `y`, dann läuft `g y`. Jeder Schritt sieht nur das
Ergebnis des vorigen.

#quiz(
  [Was ergibt `Just 4 >>= \x -> Just (x + 1) >>= \y -> Just (x * y)`?],
  choice(correct: true)[`Just 20`][Genau. Erst `x = 4`, dann `y = 5`, dann `4 * 5`. Das Lambda reicht so weit nach
    rechts wie möglich, deshalb sieht der letzte Schritt noch `x`.],
  choice[`Just 25`][`x` bleibt `4`: `y` ist ein neuer Name für das Ergebnis `5`.],
  choice[`Just 5`][Das ist das Zwischenergebnis `y`. Danach kommt noch ein Schritt.],
)

= `return`

Wie `pure` packt `return` einen Wert in die Struktur. Als Berechnung gedacht: `return x` tut nichts, außer `x`
durchzureichen. Darum ändert ein `>>= return` am Ende nichts (mehr zu dieser Regel bei den Monadengesetzen).

Aus imperativen Sprachen kennst du ein `return`, das eine Funktion beendet. Das Haskell-`return` tut das _nicht_:

```haskell
do putStr "Exorcizamus te, "
   return ()
   putStrLn "omnis immundus spiritus."
```

Hier wird beides ausgegeben. Ohne die `do`-Notation sieht man, warum: Der Ausdruck ist
`putStr "…" >> return () >> putStrLn "…"`, und `return ()` ist nur ein Schritt, der nichts tut. Die Kette geht danach
weiter.

#quiz(
  [Was gibt `putStr "a" >> return () >> putStr "b"` aus?],
  choice[`a`][`return ()` beendet nichts. Es ist eine Aktion, die nichts tut, und die Kette geht weiter.],
  choice(correct: true)[`ab`][Genau. `return ()` ist ein Schritt ohne Wirkung.],
  choice[Nichts, es ist ein Typfehler][Alle drei Teile haben einen `IO`-Typ, `(>>)` verbindet sie.],
)
