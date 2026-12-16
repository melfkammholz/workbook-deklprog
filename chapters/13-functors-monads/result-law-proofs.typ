Zeige, dass deine Instanzen für `Result` aus #xref("result-instances") die folgenden Gesetze erfüllen:

+ das Identitätsgesetz `fmap id = id`,
+ das Homomorphismusgesetz `fmap f . fmap g = fmap (f . g)`,
+ das Identitätsgesetz für Applicatives `pure id <*> v = v`,
+ das Homomorphismusgesetz für Applicatives `pure f <*> pure x = pure (f x)`.

Schreibe für jedes Gesetz und jeden Fall eine Gleichungskette, einen Schritt pro Zeile. Der Kommentar am Ende einer
Zeile nennt den Schritt zur nächsten Zeile, zum Beispiel so:
```haskell
(id . f) x   -- Definition (.)
= id (f x)   -- Definition id
= f x
```

Jeder Schritt verwendet genau eine Definition an genau einer Stelle, von links nach rechts oder von rechts nach links.
Geprüft wird dein Beweis mit den Definitionen in `result.eqt`. Wenn deine Instanzen anders aussehen, verwende hier diese.

#hint[
  Zwei Funktionen sind gleich, wenn sie für jedes Argument dasselbe Ergebnis liefern. Zeige also
  `fmap id r = id r` für jedes `r :: Result a`.
]

#hint[
  Ein `r :: Result a` ist entweder `Failure s` oder `Success x`. Unterscheide diese beiden Fälle und rechne in jedem
  Fall mit den Definitionen von `fmap`, `id` und `(.)`.
]

#hint[
  Beim Homomorphismusgesetz für Applicatives brauchst du keine Fallunterscheidung. Warum?
]

#sample[
  Den vollständigen Beweis findest du in `result.eq`.

  #steps(
    step(label: "fmap id = id")[
      Fallunterscheidung über `r`: Wir zeigen `fmap id r = id r` für `Failure s` und für `Success x`.
    ],
    step(label: "fmap f . fmap g = fmap (f . g)")[
      Fallunterscheidung über `r`.

      Im `Failure`-Fall wird die Gleichung `Failure s = fmap (f . g) (Failure s)` von rechts nach links gelesen: Die
      Definition von `fmap` gilt in beide Richtungen.
    ],
    step(label: "pure id <*> v = v")[
      Fallunterscheidung über `v`.
    ],
    step(label: "pure f <*> pure x = pure (f x)")[
      Hier ist keine Fallunterscheidung nötig: `pure` liefert immer `Success`.

      Die Definition von `pure` wird am Anfang zweimal verwendet, einmal für `pure f` und einmal für `pure x`. Das sind
      zwei Schritte, also auch zwei Zeilen.
    ],
  )
]
