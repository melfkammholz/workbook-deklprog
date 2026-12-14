In #xref("fmap-anwendung") haben wir `fmap` als verallgemeinerte Funktionsanwendung kennengelernt. Hier geht es darum,
warum das formal funktioniert. Zur Erinnerung:

```haskell
class Functor f where
  fmap :: (a -> b) -> f a -> f b
```

Zu einer Typ- oder Typkonstruktorklasse gehören normalerweise #emph[Gesetze], die ihre Instanzen erfüllen sollen. Es
liegt an uns, das sicherzustellen: *Der Compiler prüft die Gesetze nicht.*

= `fmap` erhält die Struktur

```haskell
fmap (+ 1)        [1, 2, 3]         -- [2, 3, 4]
fmap (subtract 1) (Just 1)          -- Just 0
fmap length       (Right "Mahalo")  -- Right 6
fmap length       (Left "Fehler")   -- Left "Fehler"
```

#draft-note[Widget-Idee: Kästchenbilder wie auf Folie 4. Links die Struktur mit den Werten in Kästchen, rechts dieselbe
Struktur mit den neuen Werten, dazwischen ein Pfeil mit der Funktion. Die Werte färben sich um, Konstruktoren und
Länge bleiben.]

Nur die _Werte_ werden verändert. Die Länge der Liste und die Konstruktoren bleiben gleich. Insbesondere gilt

#align(center)[`fmap length (Right "Mahalo") /= Left 6`:]

Aus einem `Right` wird nie ein `Left`, aus einem `Just` nie ein `Nothing`, aus einer Liste der Länge 3 nie eine der
Länge 6. Die Gesetze halten dieses gewünschte Verhalten fest.

= Die Gesetze

#tabs(
  label: "Gesetz",
  tab("Identität")[
    #align(center)[`fmap id == id`]

    Macht die Funktion nichts mit den Werten, bleibt die Struktur unverändert. `fmap` darf also selbst nichts an der
    Struktur ändern: keine Elemente verdoppeln, weglassen oder umsortieren, keinen Konstruktor tauschen.

    ```text
            fmap id
    f a  ──────────▶  f a
       ╲              ▲
        ╲─── id ─────╱
    ```
  ],
  tab("Homomorphismus")[
    #align(center)[`fmap f . fmap g == fmap (f . g)`]

    Die Struktur zweimal zu durchlaufen, erst mit `g`, dann mit `f`, ist dasselbe, wie sie einmal mit `f . g` zu
    durchlaufen. Das Gesetz heißt auch _Kompositionsgesetz_.

    ```text
          fmap g        fmap f
    f a  ────────▶ f b ────────▶ f c
       ╲                          ▲
        ╲──── fmap (f . g) ──────╱
    ```
  ],
)

#draft-note[Widget-Idee: die beiden Diagramme von Folie 5 als Bild statt als ASCII-Skizze.]

Gleichheit ist hier punktweise gemeint: `fmap id x == id x` für jedes `x`, und
`fmap f (fmap g x) == fmap (f . g) x` für jedes `x`. Wie man das für eine konkrete Instanz beweist, übst du in
#xref("functor-law-proofs").

= Der Compiler prüft nichts

Diese Instanz für einen eigenen Listentyp kompiliert ohne Warnung:

```haskell
data List a = Nil | Cons a (List a)

instance Functor List where
  fmap _ Nil         = Nil
  fmap f (Cons x xs) = Cons (f x) Nil
```

#quiz(
  [Ist das eine gültige `Functor`-Instanz?],
  choice[Ja, sie kompiliert und hat den richtigen Typ.][Typ und Kompilieren sagen nichts über die Gesetze. Probiere
    `fmap id (Cons 1 (Cons 2 Nil))` aus.],
  choice(correct: true)[Nein, sie verletzt das Identitätsgesetz.][Genau. `fmap id (Cons 1 (Cons 2 Nil))` ist
    `Cons 1 Nil`, nicht `Cons 1 (Cons 2 Nil)`: `fmap` wirft den Rest der Liste weg.],
  choice[Nein, sie verletzt nur das Homomorphismusgesetz.][Das Homomorphismusgesetz gilt hier sogar: Beide Seiten liefern
    höchstens ein Element. Verletzt ist das andere Gesetz.],
)

Wer sich auf `fmap` verlässt, verlässt sich auf die Gesetze. Ein Programm, das `fmap f . fmap g` zu `fmap (f . g)`
vereinfacht, darf sein Verhalten dabei nicht ändern. Mit einer Instanz wie der obigen gibt es keine solche Garantie.
