In #xref("result-instances") gewinnt bei `(<*>)` der erste Fehler. Man könnte 
die Fehler stattdessen auch sammeln:

```haskell
instance Applicative Result where
  pure = Success

  Failure s1 <*> Failure s2 = Failure (s1 ++ s2)
  Failure s1 <*> Success _  = Failure s1
  Success _  <*> Failure s2 = Failure s2
  Success f  <*> Success x  = Success (f x)
```

+ Ist das eine gültige `Applicative`-Instanz? Prüfe mindestens das Identitäts- und das Homomorphismusgesetz.
+ Passt diese Instanz zur `Monad`-Instanz aus #xref("result-instances")? Berechne dazu
  `Failure "a" <*> Failure "b"` einmal mit der Definition oben und einmal mit
  `mf <*> mx = mf >>= \f -> mx >>= \x -> return (f x)` (siehe #xref("gesetze-als-anwendung")).
+ Die ersten drei Gleichungen liegen fest, nur bei `Failure s1 <*> Failure s2` gibt es Spielraum. Möglich wären
  etwa `Failure s1`, `Failure s2`, `Failure (s1 ++ s2)` oder `Failure (s2 ++ s1)`. Welche davon ergeben eine gültige
  `Applicative`-Instanz? Welche passen zur `Monad`-Instanz?
+ Kann man `(>>=)` so ändern, dass es ebenfalls alle Fehler sammelt?

#hint[
  Bei den Gesetzen steht links von `(<*>)` immer ein `pure …`, also ein `Success`. Wo kommt dann der neue Fall
  `Failure s1 <*> Failure s2` überhaupt vor?
]

#hint[
  Zum Spielraum: Im Kompositionsgesetz `pure (.) <*> u <*> v <*> w = u <*> (v <*> w)` können `u`, `v` und `w` alle drei
  ein `Failure` sein. Setze `Failure "a"`, `Failure "b"` und `Failure "c"` ein und rechne beide Seiten für jede
  Variante aus. Welche Eigenschaft muss die Verknüpfung der beiden Fehlermeldungen haben?
]

#hint[
  Für die letzte Frage: Was bekommt die Fortführung `f` in `Failure s >>= f` als Argument? Kann `(>>=)` herausfinden,
  welche Fehler `f` noch liefern würde?
]

#sample[
  + Ja. In den Gesetzen für Identität und Homomorphismus steht links immer ein `Success`, dort ändert sich nichts.
    Auch Vertauschung und Komposition gelten, weil `(++)` assoziativ ist.
  + Nein. Mit der neuen Instanz ist `Failure "a" <*> Failure "b" = Failure "ab"`. Über `(>>=)` definiert ist es
    ```haskell
      Failure "a" >>= \f -> Failure "b" >>= \x -> return (f x)
    = Failure "a"
    ```
    `(>>=)` bricht nach dem ersten Fehler ab. Die beiden Definitionen von `(<*>)` widersprechen sich, obwohl wir
    erwarten, dass sie übereinstimmen, wenn es eine `Monad`-Instanz gibt.
  + Schreibe `Failure s1 <*> Failure s2 = Failure (s1 ⊕ s2)` für eine Verknüpfung `⊕`. Identität, Homomorphismus und
    Vertauschung sagen über `⊕` nichts, weil in ihnen höchstens ein `Failure` vorkommt. Im Kompositionsgesetz mit drei
    Fehlern ergibt die linke Seite `Failure ((a ⊕ b) ⊕ c)` und die rechte `Failure (a ⊕ (b ⊕ c))`. Die Gesetze
    verlangen also nur, dass `⊕` assoziativ ist. Das gilt für alle vier Varianten: `s1` (der erste Fehler gewinnt),
    `s2` (der letzte gewinnt), `s1 ++ s2` und `s2 ++ s1`. Alle vier sind gültige Applicatives.

    Zur `Monad`-Instanz passt aber nur `Failure s1`. Mit der Definition von `(<*>)` über `(>>=)` aus der zweiten Frage
    gilt
    ```haskell
      Failure s1 <*> Failure s2
    = Failure s1 >>= \f -> Failure s2 >>= \x -> return (f x)
    = Failure s1
    ```
    `(>>=)` sieht sich die Fortführung gar nicht an, wenn links schon ein `Failure` steht, und damit auch nicht
    `Failure s2`. Gibt es eine `Monad`-Instanz, legt sie also auch diesen Fall von `(<*>)` fest: Der Spielraum
    besteht nur, solange `Result` bloß ein Applicative ist.
  + Nein. Bei `Failure s >>= f` gibt es keinen Wert vom Typ `a`, mit dem man `f` aufrufen könnte. Welche Fehler die
    Fortführung liefern würde, ist also unbekannt: Bei einer Monade bestimmt das Ergebnis einer Berechnung, _welche_
    Berechnung als nächste kommt. Bei `(<*>)` stehen dagegen beide Berechnungen schon fest, deshalb kann es beide
    Fehler kennen.
]
