Ketten aus `(>>=)` und `(>>)` werden schnell unübersichtlich. Die `do`-Notation schreibt dieselbe Folge von
Berechnungen so, wie du es aus imperativen Sprachen kennst.

= Eine Folge von Schritten

Die Funktion `inc` liest eine Zahl, gibt sie um eins erhöht aus und liefert sie zurück:

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    *Python*
    ```python

    def inc():
        x = int(input())
        y = x + 1
        print(y)
        return y
    ```
  ],
  [
    *Haskell*
    ```haskell
    inc :: IO Int
    inc = do
      x <- read <$> getLine
      let y = x + 1
      print y
      return y
    ```
  ],
)

Die Unterschiede liegen im Detail:

- `x <- e` führt die Berechnung `e` aus und bindet ihr _Ergebnis_ an `x`. `e` hat einen Typ `IO a`, `x` dann den Typ
  `a`.
- `let y = …` gibt einem gewöhnlichen Wert einen Namen. Hier wird nichts ausgeführt.
- Eine Zeile ohne `<-`, wie `print y`, wird ausgeführt und ihr Ergebnis verworfen.
- `return y` ist der letzte Schritt und liefert `y` als Ergebnis. Es beendet nichts, siehe #xref("bind-fortfuehrung").

= Nur Zucker

Die `do`-Notation ist syntaktischer Zucker: Der Compiler übersetzt sie in Anwendungen von `(>>=)` und `(>>)`.

#grid(
  columns: (1fr, 1fr),
  gutter: 1em,
  [
    `do`-Notation
    ```haskell
    do
      x <- mx
      f x
      return y
    ```
  ],
  [
    `(>>=)` und `(>>)`
    ```haskell

    mx       >>= \x ->
    f x      >>
    return y
    ```
  ],
)

Jedes `x <- mx` wird zu `mx >>= \x -> …`, jede Zeile ohne `<-` zu `… >> …`, und `let y = e` zu `let y = e in …`. Alles
Weitere steht im Rumpf des Lambdas, darum kennen die späteren Zeilen `x`.

Weil es nur Zucker ist, funktioniert `do` für _jede_ Monade, nicht nur für `IO`:

```haskell
pairs :: [(Int, Char)]
pairs = do
  n <- [1, 2]
  c <- "ab"
  return (n, c)
-- [(1, 'a'), (1, 'b'), (2, 'a'), (2, 'b')]
```

#quiz(
  [Wie lautet `do { s <- getLine; putStrLn s; return (length s) }` ohne `do`?],
  choice(correct: true)[`getLine >>= \s -> putStrLn s >> return (length s)`][Genau. Das `s` ist im ganzen Rest
    bekannt, weil der Rest im Lambda steht.],
  choice[`getLine >> putStrLn s >> return (length s)`][Mit `(>>)` wird das Ergebnis von `getLine` verworfen. Woher
    käme dann `s`?],
  choice[`putStrLn getLine >>= return . length`][`putStrLn` erwartet einen `String`, keine Aktion `IO String`.],
)

#quiz(
  [In einem `do`-Block für `IO` steht `let x = getLine`. Welchen Typ hat `x`?],
  choice[`String`][`let` führt nichts aus. Es gibt nur dem Ausdruck `getLine` einen Namen.],
  choice(correct: true)[`IO String`][Genau. `x` ist die Aktion selbst. Erst `s <- x` würde sie ausführen.],
)
