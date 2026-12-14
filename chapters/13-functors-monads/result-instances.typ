Gegeben ist der folgende Datentyp für Berechnungen, die mit einer Fehlermeldung scheitern können:

#align(center)[`data Result a = Failure String | Success a`]

Gib eine `Functor`-, eine `Applicative`- und eine `Monad`-Instanz für den Typkonstruktor `Result` an. Bei mehreren
Fehlern soll der erste „gewinnen“: Sind beide Argumente von `(<*>)` ein `Failure`, ist das Ergebnis das linke.

Die Tests prüfen neben einigen Beispielen auch die Gesetze aus #xref("fmap-struktur") und
#xref("gesetze-als-anwendung") mit QuickCheck.

#hint[
  Ein `Failure` enthält keinen Wert vom Typ `a`. Was bleibt `fmap` dann anderes übrig, als es unverändert
  durchzureichen? Achte darauf, dass `Failure s` auf beiden Seiten einen anderen Typ hat.
]

#hint[
  Für `(<*>)` gibt es vier Fälle: `Failure` oder `Success` links, `Failure` oder `Success` rechts. Schreibe sie als
  Tabelle auf, bevor du sie programmierst.
]

#hint[
  `return` muss nicht definiert werden: Die Standarddefinition ist `return = pure`.
]

#sample[
  ```haskell
  instance Functor Result where
    fmap _ (Failure s) = Failure s
    fmap f (Success x) = Success (f x)
  ```

  Ein `Success` wird von `f` bearbeitet, ein `Failure` fährt unverändert durch. `f` kann _nicht_ scheitern: Es gibt
  keinen Wechsel auf das `Failure`-Gleis.

  ```haskell
  instance Applicative Result where
    pure = Success

    Failure s <*> _         = Failure s
    _         <*> Failure s = Failure s
    Success f <*> Success x = Success (f x)
  ```

  #table(
    columns: 3,
    table.header([`<*>`], [`Failure s2`], [`Success x`]),
    [`Failure s1`], [`Failure s1`], [`Failure s1`],
    [`Success f`], [`Failure s2`], [`Success (f x)`],
  )

  ```haskell
  instance Monad Result where
    Failure s >>= _ = Failure s
    Success x >>= f = f x
  ```

  In `mx >>= f >>= g >>= h` kann jetzt jede Funktion _selbst_ auf das `Failure`-Gleis wechseln. Ist man einmal dort,
  werden alle weiteren Funktionen übersprungen.
]

#draft-note[Widget-Idee: Zwei-Gleise-Diagramm wie auf Folien 15 und 20: oben das `Success`-Gleis mit den Funktionen
als Kästchen, unten das `Failure`-Gleis. Bei `fmap` keine Weiche, bei `>>=` nach jeder Funktion eine Weiche nach
unten. Man wählt Eingabe und Funktionen und sieht, welchen Weg der Wert nimmt.]
