#import "/chapters/17-computation/lib/term-tree.typ": n, term-trees

// One round: both types split into the two arguments and the result, the left type above the right one, so that the
// long types fit and the place where they differ is easy to see.
#let round(a0, b0, r0, a1, b1, r1) = align(center, table(
  columns: 2,
  align: left,
  table.header([], [$sigma_k (t_0)$, darunter $sigma_k (t_1)$]),
  [Argument 1], [#a0 \ #a1],
  [Argument 2], [#b0 \ #b1],
  [Ergebnis], [#r0 \ #r1],
))

In der Aufgabe #xref("fmap-fmap-fmap") hast du den Typ von `fmap fmap fmap` mit Gleichungen hergeleitet.
Dabei musstest du selbst entscheiden, welche Gleichung du als Nächstes ansiehst und wo du einsetzt. Mit dem
Unifikationsalgorithmus geht es ohne solche Entscheidungen.

= Was unifizieren wir?

`fmap` kommt dreimal vor, also schreiben wir seinen Typ dreimal mit frischen Variablen auf:

```haskell
fmap1 :: (a1 -> b1) -> f1 a1 -> f1 b1
fmap2 :: (a2 -> b2) -> f2 a2 -> f2 b2
fmap3 :: (a3 -> b3) -> f3 a3 -> f3 b3
```

`fmap1` bekommt zwei Argumente, zuerst `fmap2` und dann `fmap3`. Wir könnten die beiden Anwendungen nacheinander
untersuchen. Kürzer ist es, beide Argumente auf einmal einzusetzen: Der Typ von `fmap1` muss zu
`(Typ von fmap2) -> (Typ von fmap3) -> r` passen. Unsere beiden Terme sind also:

#align(center, table(
  columns: 3,
  align: left,
  table.header([], [$t_0$], [$t_1$]),
  [Argument 1], [`a1 -> b1`], [`(a2 -> b2) -> f2 a2 -> f2 b2`],
  [Argument 2], [`f1 a1`], [`(a3 -> b3) -> f3 a3 -> f3 b3`],
  [Ergebnis], [`f1 b1`], [`r`],
))

Jede Spalte ist *ein* Typ, nur auf drei Zeilen verteilt. Wir vergleichen darum von oben nach unten und in
jeder Zeile von links nach rechts.

= Variablen für Konstruktoren

Eine Sache ist neu: In `f1 a1` steht an der Stelle des Konstruktors eine *Variable*. In unseren Termen dürfen
Variablen aber nur Blätter sein. Wir schreiben deshalb jede Anwendung eines Typs auf ein Argument mit einem
eigenen Funktor `app` mit zwei Argumenten. Aus `f1 a1` wird `app(f1, a1)`, und `->` ist nur noch eine
Konstante. Aus `s -> t`, also `(->) s t`, wird `app(app(->, s), t)`.

So sieht das zweite Argument aus, links von `fmap1` verlangt und rechts der Typ von `fmap3`:

#align(center, diagram(term-trees(
  (
    tree: n(`app`, n(`f1`, mark: true), n(`a1`)),
    caption: `f1 a1`,
  ),
  (
    tree: n(`app`, n(`app`, n(`->`), n(`a3 -> b3`), mark: true), n(`f3 a3 -> f3 b3`)),
    caption: `(a3 -> b3) -> f3 a3 -> f3 b3`,
  ),
)))

Die Blätter `a3 -> b3` und `f3 a3 -> f3 b3` sind abgekürzt, eigentlich sind auch sie Bäume. An der Wurzel stimmen beide überein.
Danach steht `f1` neben `(->) (a3 -> b3)`, einem Funktionstyp, dem noch das Ergebnis fehlt. Genau so
einen Typ mit einem fehlenden Argument brauchen wir für einen `Functor`.

= Der Verlauf

In der Beschriftung jeder Runde steht, welche Variable wir binden. Die beiden Typen stehen ab jetzt untereinander,
damit du sie leichter vergleichen kannst.

#steps(
  step(label: "Runde 0: a1")[
    Wir beginnen mit $sigma_0 = emptyset$:
    #round(
      [`a1 -> b1`], [`f1 a1`], [`f1 b1`],
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Zuerst unterscheiden sich `a1` und `a2 -> b2`. Wir binden
    #align(center)[`a1` $|->$ `a2 -> b2`]
  ],
  step(label: "Runde 1: b1")[
    `a1` ist auch im zweiten Argument ersetzt:
    #round(
      [`(a2 -> b2) -> b1`], [`f1 (a2 -> b2)`], [`f1 b1`],
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Jetzt stehen `b1` und `f2 a2 -> f2 b2` untereinander:
    #align(center)[`b1` $|->$ `f2 a2 -> f2 b2`]
  ],
  step(label: "Runde 2: f1")[
    Die ersten Argumente stimmen überein:
    #round(
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`f1 (a2 -> b2)`], [`f1 (f2 a2 -> f2 b2)`],
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Das ist die Stelle aus dem Bild oben, `f1` trifft auf `(->) (a3 -> b3)`:
    #align(center)[`f1` $|->$ `(->) (a3 -> b3)`]
  ],
  step(label: "Runde 3: a2")[
    Aus `f1 t` wird überall `(->) (a3 -> b3) t`, also `(a3 -> b3) -> t`:
    #round(
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`(a3 -> b3) -> a2 -> b2`], [`(a3 -> b3) -> f2 a2 -> f2 b2`],
      [`(a2 -> b2) -> f2 a2 -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Im zweiten Argument stehen jetzt `a2` und `f3 a3` untereinander:
    #align(center)[`a2` $|->$ `f3 a3`]
    `a2` kommt in den alten Zuordnungen für `a1` und `b1` vor. Durch die Komposition ändern sie sich mit, zum Beispiel
    wird `a1` jetzt auf `f3 a3 -> b2` abgebildet.
  ],
  step(label: "Runde 4: b2")[
    #round(
      [`(f3 a3 -> b2) -> f2 (f3 a3) -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> b2`], [`(a3 -> b3) -> f2 (f3 a3) -> f2 b2`],
      [`(f3 a3 -> b2) -> f2 (f3 a3) -> f2 b2`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Genauso geht es mit `b2` weiter:
    #align(center)[`b2` $|->$ `f3 b3`]
  ],
  step(label: "Runde 5: r")[
    #round(
      [`(f3 a3 -> f3 b3) -> f2 (f3 a3) -> f2 (f3 b3)`], [`(a3 -> b3) -> f3 a3 -> f3 b3`],
      [`(a3 -> b3) -> f2 (f3 a3) -> f2 (f3 b3)`],
      [`(f3 a3 -> f3 b3) -> f2 (f3 a3) -> f2 (f3 b3)`], [`(a3 -> b3) -> f3 a3 -> f3 b3`], [`r`],
    )
    Beide Argumente stimmen überein. Es bleibt das Ergebnis:
    #align(center)[`r` $|->$ `(a3 -> b3) -> f2 (f3 a3) -> f2 (f3 b3)`]
  ],
  step(label: "Runde 6")[
    Links und rechts steht derselbe Typ, die Unstimmigkeitsmenge ist leer. $sigma_6$ ist ein allgemeinster Unifikator:
    #align(center, table(
      columns: 2,
      align: left,
      table.header([Variable], [$sigma_6$]),
      [`a1`], [`f3 a3 -> f3 b3`],
      [`b1`], [`f2 (f3 a3) -> f2 (f3 b3)`],
      [`f1`], [`(->) (a3 -> b3)`],
      [`a2`], [`f3 a3`],
      [`b2`], [`f3 b3`],
      [`r`], [`(a3 -> b3) -> f2 (f3 a3) -> f2 (f3 b3)`],
    ))
  ],
)

= Das Ergebnis ablesen

Der gesuchte Typ ist der, auf den $sigma_6$ die Variable `r` abbildet. Wir benennen die Variablen noch um:

```haskell
fmap fmap fmap :: (Functor f, Functor g) => (a -> b) -> f (g a) -> f (g b)
```

Um die Klassen kümmert sich der Algorithmus nicht. Nach der Unifikation sehen wir nach, was aus ihnen geworden ist. Jedes `fmap`
verlangt eine `Functor`-Instanz, hier für `f1`, `f2` und `f3`. `f2` und `f3` sind noch Variablen und bleiben
als Bedingungen im Typ stehen. `f1` ist dagegen zu `(->) (a3 -> b3)` geworden. Dafür gibt es
eine Instanz, und die Bedingung fällt weg.

#remark[
  Vergleiche das mit der SLD-Resolution: Dort interessieren uns am Ende nur die Variablen der Anfrage, hier
  nur `r`. Alle anderen Variablen haben wir unterwegs für die Rechnung gebraucht.
]

#quiz(
  [In Runde 2 binden wir `f1` an `(->) (a3 -> b3)`. Warum nicht an den ganzen Typ
   `(a3 -> b3) -> f3 a3 -> f3 b3`?],
  choice[Weil der Vorkommenstest anschlägt.][`f1` kommt in dem Typ nicht vor.],
  choice(correct: true)[Weil links nicht `f1` allein steht, sondern `f1` mit einem Argument.][Genau: Beide
    Typen sind Anwendungen. Das Argument links passt zum letzten Argument von `->`, und für `f1` bleibt der
    Rest.],
  choice[Weil Variablen nur an Variablen gebunden werden.][Variablen dürfen an beliebige Terme gebunden werden,
    in denen sie nicht vorkommen.],
)

#draft-note[Das Widget zum Algorithmus könnte auch diesen Verlauf zeigen, mit Typen statt Prolog-Termen.]

#practice("fmap-fmap-fmap")
