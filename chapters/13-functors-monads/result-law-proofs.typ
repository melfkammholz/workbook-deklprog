Zeige, dass deine Instanzen für `Result` aus #xref("result-instances") die folgenden Gesetze erfüllen:

+ das Identitätsgesetz `fmap id = id`,
+ das Homomorphismusgesetz `fmap f . fmap g = fmap (f . g)`,
+ das Identitätsgesetz für Applicatives `pure id <*> v = v`,
+ das Homomorphismusgesetz für Applicatives `pure f <*> pure x = pure (f x)`.

Schreibe zu jedem Schritt, welche Definition du anwendest.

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
  Die Kommentare geben jeweils an, welche Definition im nächsten Schritt angewendet wird.

  #steps(
    step(label: "fmap id = id")[
      Fallunterscheidung über `r`.

      ```haskell
        fmap id (Failure s)   -- Def. fmap
      = Failure s             -- Def. id
      = id (Failure s)

        fmap id (Success x)   -- Def. fmap
      = Success (id x)        -- Def. id
      = Success x             -- Def. id
      = id (Success x)
      ```
    ],
    step(label: "fmap f . fmap g = fmap (f . g)")[
      Fallunterscheidung über `r`.

      ```haskell
        (fmap f . fmap g) (Failure s)   -- (.)
      = fmap f (fmap g (Failure s))     -- fmap
      = fmap f (Failure s)              -- fmap
      = Failure s                       -- fmap
      = fmap (f . g) (Failure s)

        (fmap f . fmap g) (Success x)   -- (.)
      = fmap f (fmap g (Success x))     -- fmap
      = fmap f (Success (g x))          -- fmap
      = Success (f (g x))               -- (.)
      = Success ((f . g) x)             -- fmap
      = fmap (f . g) (Success x)
      ```

      Im `Failure`-Fall wird die Gleichung `Failure s = fmap (f . g) (Failure s)` von rechts nach links gelesen: Die
      Definition von `fmap` gilt in beide Richtungen.
    ],
    step(label: "pure id <*> v = v")[
      Fallunterscheidung über `v`.

      ```haskell
        pure id <*> Failure s     -- pure
      = Success id <*> Failure s  -- (<*>)
      = Failure s

        pure id <*> Success x     -- pure
      = Success id <*> Success x  -- (<*>)
      = Success (id x)            -- id
      = Success x
      ```
    ],
    step(label: "pure f <*> pure x = pure (f x)")[
      Hier ist keine Fallunterscheidung nötig: `pure` liefert immer `Success`.

      ```haskell
        pure f <*> pure x        -- pure
      = Success f <*> Success x  -- (<*>)
      = Success (f x)            -- pure
      = pure (f x)
      ```
    ],
  )
]
