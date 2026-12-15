+ Welchen Typ hat `fmap fmap fmap`? Leite ihn per Unifikation her, ohne GHCi zu fragen. Der Typ gibt dir ein Gefühl
  dafür, was die Funktion machen könnte.
+ Für welchen Typkonstruktor wird bei der Herleitung eine `Functor`-Instanz gebraucht? Definiere sie.
+ Was macht `fmap fmap fmap`? Was ergibt `fmap fmap fmap (+ 1) [Just 1, Nothing, Just 3]`?

#hint[
  Jede gute Unifikation beginnt mit _frischen Variablen_:
  ```haskell
  fmap1 :: (a1 -> b1) -> f1 a1 -> f1 b1
  fmap2 :: (a2 -> b2) -> f2 a2 -> f2 b2
  fmap3 :: (a3 -> b3) -> f3 a3 -> f3 b3
  ```
]

#hint[
  Funktionsanwendung ist linksassoziativ: `fmap1 fmap2 fmap3 = (fmap1 fmap2) fmap3`. `fmap2` ist also das _erste_
  Argument von `fmap1`, `fmap3` das _zweite_, und das Ergebnis hat den Typ `f1 b1`. Schreibe die Gleichungen auf, die
  daraus folgen.
]

#hint[
  `f1 a1` muss zum Typ von `fmap3` passen, also zu `(a3 -> b3) -> (f3 a3 -> f3 b3)`. Schreibe den Funktionspfeil
  präfix: `(->) (a3 -> b3) (f3 a3 -> f3 b3)`. Was ist dann `f1`?
]

#sample[
  #steps(
    step(label: "Gleichungen")[
      #table(
        columns: 2,
        table.header([Grund], [Gleichung #sym.arrow.double Folgerung]),
        [`fmap2` ist 1. Argument],
        [`a1 -> b1 ~ (a2 -> b2) -> f2 a2 -> f2 b2` \
         #sym.arrow.double `a1 ~ a2 -> b2`, `b1 ~ f2 a2 -> f2 b2`],
        [`fmap3` ist 2. Argument],
        [`f1 a1 ~ (a3 -> b3) -> (f3 a3 -> f3 b3)` \
         `f1 a1 ~ (->) (a3 -> b3) (f3 a3 -> f3 b3)` \
         #sym.arrow.double `f1 ~ (->) (a3 -> b3)`, `a1 ~ f3 a3 -> f3 b3`],
        [`a1` kommt zweimal vor],
        [`a2 -> b2 ~ f3 a3 -> f3 b3` \
         #sym.arrow.double `a2 ~ f3 a3`, `b2 ~ f3 b3`],
      )

      Wichtig: `f1` ist der Funktionstyp-Konstruktor `(->) (a3 -> b3)`!
    ],
    step(label: "Einsetzen")[
      Der Ergebnistyp ist `f1 b1`. Wir setzen Schritt für Schritt ein:

      ```haskell
        f1 b1                                   -- f1 ~ (->) (a3 -> b3)
      = (->) (a3 -> b3) b1                      -- (->) infix schreiben
      = (a3 -> b3) -> b1                        -- b1 ~ f2 a2 -> f2 b2
      = (a3 -> b3) -> (f2 a2 -> f2 b2)          -- (->) ist rechtsassoziativ
      = (a3 -> b3) -> f2 a2 -> f2 b2            -- a2 ~ f3 a3
      = (a3 -> b3) -> f2 (f3 a3) -> f2 b2       -- b2 ~ f3 b3
      = (a3 -> b3) -> f2 (f3 a3) -> f2 (f3 b3)
      ```

      Umbenannt:

      ```haskell
      fmap fmap fmap :: (Functor f, Functor g) => (a -> b) -> f (g a) -> f (g b)
      ```
    ],
    step(label: "Die Instanz")[
      Für `f1 = (->) r` brauchen wir diese Instanz (die Prelude hat sie schon):

      ```haskell
      instance Functor ((->) r) where
        fmap f g = f . g    -- also: fmap = (.)
      ```

      Der Typ passt: `fmap :: (a -> b) -> (r -> a) -> (r -> b)` ist genau der Typ von `(.)`.
    ],
    step(label: "Bedeutung")[
      Mit `fmap1 = (.)` gilt `fmap fmap fmap = fmap . fmap`. Eine Funktion wird _zwei Strukturen tief_ angewendet:

      ```haskell
      fmap fmap fmap (+ 1) [Just 1, Nothing, Just 3]
        = (fmap . fmap) (+ 1) [Just 1, Nothing, Just 3]
        = fmap (fmap (+ 1)) [Just 1, Nothing, Just 3]
        = [Just 2, Nothing, Just 4]
      ```
    ],
  )
]

#remark[
  In #xref("typ-fmap-fmap-fmap") leiten wir denselben Typ noch einmal her, dann mit dem Unifikationsalgorithmus aus dem
  Prolog-Teil.
]

#draft-note[Widget-Idee: Unifikation Schritt für Schritt (Folien 22–24): die Gleichungstabelle füllt sich Zeile für
Zeile, und beim Einsetzen wird jeweils die ersetzte Variable hervorgehoben. Dazu ein Kästchenbild wie auf Folie 25:
eine Liste von `Maybe`s, auf die `fmap fmap fmap (+ 1)` zwei Ebenen tief wirkt.]
