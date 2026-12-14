Wie für `Functor` (siehe #xref("fmap-struktur")) gibt es auch für `Applicative` und `Monad` Gesetze. Und wieder prüft
der Compiler sie nicht. Die meisten lassen sich gut merken, wenn man sie mit der gewöhnlichen Funktionsanwendung
vergleicht.

= Gesetze zu Applicatives

Vergleiche jeweils mit der „normalen“ Funktionsanwendung ohne Struktur:

#table(
  columns: 3,
  table.header([Gesetz], [Mit Struktur], [Ohne Struktur]),
  [Identität], [`pure id <*> v = v`], [`id v = v`],
  [Homomorphismus], [`pure f <*> pure x = pure (f x)`], [`pure` hebt die Anwendung in die Struktur],
  [Vertauschung], [`u <*> pure y = pure ($ y) <*> u`], [`u $ y = ($ y) u`],
  [Komposition], [`pure (.) <*> u <*> v <*> w` \ #h(1em) `= u <*> (v <*> w)`], [`(.) u v w = u (v w)`],
)

- *Identität:* im Wesentlichen das Identitätsgesetz von `fmap`, denn `fmap f x = pure f <*> x`.
- *Homomorphismus:* Es ist egal, ob wir erst anwenden und dann in die Struktur heben oder umgekehrt. `pure` fügt
  keine Wirkung hinzu.
- *Vertauschung:* Steckt nur das Argument ohne Wirkung in der Struktur, ist es egal, ob wir die Funktion auf das
  Argument oder „das Argument auf die Funktion“ anwenden.
- *Komposition:* `(<*>)` ist assoziativ in dem Sinne, dass es egal ist, ob wir erst `u` und `v` komponieren und dann
  auf `w` anwenden oder nacheinander anwenden.

Im Folgenden geht es vor allem um die ersten beiden Gesetze.

#quiz(
  [Für Listen gilt `pure x = [x]`. Was ergibt `pure (+ 1) <*> pure 2` bei Listen?],
  choice[`[2, 3]`][`pure 2` ist `[2]`, das Ergebnis enthält also nur einen Wert.],
  choice(correct: true)[`[3]`][Genau, und das ist `pure 3`. So verlangt es das Homomorphismusgesetz.],
  choice[`[(+ 1), 2]`][Das ist kein gültiger Ausdruck: Listen in Haskell haben einen einzigen Elementtyp.],
)

= Gesetze zu Monaden

#table(
  columns: 2,
  table.header([Gesetz], [Gleichung]),
  [Linksneutralität von `return`], [`return x >>= f = f x`],
  [Rechtsneutralität von `return`], [`m >>= return = m`],
  [Assoziativität von `(>>=)`], [`(m >>= f) >>= g = m >>= (\x -> f x >>= g)`],
)

+ `return` hebt nur einen Wert in die Struktur, ohne zusätzliche Wirkung. Ihn danach mit `f` fortzuführen, ist
  dasselbe, wie `f` direkt anzuwenden.
+ Wie bei den Identitätsgesetzen zuvor: Fortführen mit `return` verändert nichts.
+ Wie wir die Berechnungen klammern, ist egal. Solange ihre Reihenfolge gleich bleibt, ändert sich das Ergebnis nicht.

In der `do`-Notation (siehe #xref("do-notation-einfuehrung")) sagt das dritte Gesetz, dass man einen `do`-Block in
einen anderen einsetzen darf, ohne dass sich etwas ändert:

```haskell
do y <- do x <- m          do x <- m
           f x       ==       y <- f x
   g y                        g y
```

= Monadengesetze mit `(>=>)`

Mit der _Kleisli-Komposition_ (siehe #xref("kleisli")) werden die Gesetze besonders einprägsam:

```haskell
(>=>) :: Monad m => (a -> m b) -> (b -> m c) -> (a -> m c)
f >=> g = \x -> f x >>= g
```

#table(
  columns: 2,
  table.header([Monadengesetze], [Zum Vergleich: Funktionen]),
  [`return >=> f = f`], [`id . f = f`],
  [`f >=> return = f`], [`f . id = f`],
  [`(f >=> g) >=> h = f >=> (g >=> h)`], [`(f . g) . h = f . (g . h)`],
)

`return` ist neutrales Element, `(>=>)` ist assoziativ, genau wie `id` und `(.)`. Monadische Funktionen
`a -> m b` lassen sich also so verlässlich komponieren wie gewöhnliche Funktionen.

#quiz(
  [Welches Gesetz sagt, dass `Just 3 >>= return` dasselbe ist wie `Just 3`?],
  choice[Linksneutralität][Dort steht `return` links: `return x >>= f`.],
  choice(correct: true)[Rechtsneutralität][Genau: `m >>= return = m` mit `m = Just 3`.],
  choice[Assoziativität][Hier wird nichts umgeklammert, es gibt nur ein `(>>=)`.],
)

= `fmap` und `(<*>)` aus `(>>=)`

Jede Monade ist automatisch ein Applicative und ein Funktor:

```haskell
fmap f mx = mx >>= return . f
mf <*> mx = mf >>= \f -> mx >>= \x -> return (f x)
```

In der `do`-Notation:

```haskell
mf <*> mx = do
  f <- mf
  x <- mx
  return (f x)
```

Wenn es eine `Monad`-Instanz gibt, *erwarten* wir, dass sich `fmap` und `(<*>)` genau so verhalten. Auch das prüft der
Compiler nicht. In #xref("monad-from-bind") leitest du die Definitionen selbst her.

#quiz(
  [Bei der Monade für `Maybe`: Was ergibt nach den Definitionen oben `Nothing <*> undefined`?],
  choice(correct: true)[`Nothing`][Genau. `Nothing >>= …` ist `Nothing`, ohne die Fortführung anzusehen. `mx` wird gar
    nicht ausgewertet.],
  choice[Ein Fehler wegen `undefined`][`undefined` wird nur ausgewertet, wenn sein Wert gebraucht wird. Wird er das
    hier?],
  choice[`Just undefined`][Das Ergebnis kann kein `Just` sein, wenn schon die Funktion fehlt.],
)
