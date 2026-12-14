In Haskell definieren wir Funktionen: Eine Funktion bildet jede Eingabe auf genau
ein Ergebnis ab, und sie wird immer in diese eine Richtung ausgewertet. In Prolog
definieren wir stattdessen _Relationen_: Wir legen fest, welche Objekte
zueinander in Beziehung stehen. Eine Relation hat keine Richtung. Was Eingabe
und was Ergebnis ist, entscheidet erst die Frage, die wir stellen.

Warum das nützlich ist, sehen wir an einem kleinen Beispiel.

= Ein Stammbaum der Tiere

Wir ordnen ein paar Tiere in Gruppen ein:

- Tier
  - Säugetier: Hund, Katze, Wal
  - Vogel: Pinguin, Adler
  - Fisch: Lachs

In Haskell liegt es nahe, jedem Taxon die Gruppe zuzuordnen, zu der es direkt
gehört. `Animal` ist die oberste Gruppe und gehört zu keiner, darum liefert
`parent` einen `Maybe`-Wert.

```haskell
data Taxon = Animal
           | Mammal | Bird | Fish
           | Dog | Cat | Whale | Penguin | Eagle | Salmon
  deriving (Show, Eq, Enum, Bounded)

parent :: Taxon -> Maybe Taxon
parent Mammal  = Just Animal
parent Bird    = Just Animal
parent Fish    = Just Animal
parent Dog     = Just Mammal
parent Cat     = Just Mammal
parent Whale   = Just Mammal
parent Penguin = Just Bird
parent Eagle   = Just Bird
parent Salmon  = Just Fish
parent Animal  = Nothing
```

Nach oben zu gehen, ist einfach: Wir folgen der Funktion, bis sie `Nothing`
liefert.

```haskell
ancestors :: Taxon -> [Taxon]
ancestors x = case parent x of
                Nothing -> []
                Just p  -> p : ancestors p
```

Nach unten zu gehen, ist schwieriger. `parent` lässt sich nicht rückwärts
ausführen. Also probieren wir _alle_ Taxa durch und behalten die, die direkt
zu `x` gehören:

```haskell
children :: Taxon -> [Taxon]
children x = [c | c <- [minBound .. maxBound], parent c == Just x]

descendants :: Taxon -> [Taxon]
descendants p = concatMap (\c -> c : descendants c) (children p)
```

Und für eine Ja/Nein-Frage brauchen wir noch eine Funktion:

```haskell
isKindOf :: Taxon -> Taxon -> Bool
isKindOf x y = y `elem` ancestors x
```

= Fünf Fragen, viele Funktionen

Mit diesem Programm wollen wir ein paar Fragen beantworten.

#tabs(label: "Frage",
  tab("Lachs ein Fisch?")[
    Ist ein Lachs ein Fisch?
    ```haskell
    ghci> isKindOf Salmon Fish
    True
    ```
  ],
  tab("Adler ein Tier?")[
    Ist ein Adler ein Tier?
    ```haskell
    ghci> isKindOf Eagle Animal
    True
    ```
  ],
  tab("Welche Vögel?")[
    Welche Vögel gibt es?
    ```haskell
    ghci> children Bird
    [Penguin,Eagle]
    ```
  ],
  tab("Welche Tiere?")[
    Welche Tiere gibt es?
    ```haskell
    ghci> descendants Animal
    [Mammal,Dog,Cat,Whale,Bird,Penguin,Eagle,Fish,Salmon]
    ```
  ],
  tab("Wie Hunde?")[
    Welche Tiere gehören zur gleichen Klasse wie Hunde?
    ```haskell
    ghci> maybe [] children (parent Dog)
    [Dog,Cat,Whale]
    ```
  ],
)

Jede Frage geht die Daten in eine andere Richtung durch, und für fast jede
Richtung haben wir eine eigene Funktion geschrieben. Dabei steckt das Wissen
nur an einer Stelle: in `parent`. Alles andere ist Code, der dieses Wissen in
die gewünschte Richtung umbaut.

#quiz(
  [Warum durchsucht `children` alle Taxa, statt `parent` einfach zu benutzen?],
  choice[Weil Listen-Comprehensions schneller sind][Um Geschwindigkeit geht es nicht. `children` ist sogar langsam, weil es jedes Taxon anfasst.],
  choice(correct: true)[Weil eine Funktion nur von der Eingabe zum Ergebnis ausgewertet werden kann][Genau: `parent` beantwortet "Zu welcher Gruppe gehört `x`?", aber nicht "Welche Taxa gehören zu `x`?". Für die Umkehrung bleibt nur, alle Kandidaten auszuprobieren. Das geht hier nur, weil `Taxon` endlich ist und `Enum` und `Bounded` hat.],
  choice[Weil `parent` ein `Maybe` liefert][Auch ohne `Maybe`, etwa mit `parent :: Taxon -> Taxon` und einem Sonderfall für `Animal`, könnten wir `parent` nicht rückwärts auswerten.],
)

= Der Wunsch: nach `x` auflösen

Schön wäre es, wenn wir die Gleichung
```haskell parent x == Just Bird```
einfach nach `x` auflösen könnten, so wie in der Mathematik: "Für welche `x`
gilt das?" Dann bräuchten wir `children` nicht.

In Haskell geht das nicht, denn jede Variable steht dort für einen festen Wert.
Bevor `parent x` ausgewertet wird, muss `x` schon bekannt sein. Was wir uns
wünschen, ist eine _freie logische Variable_: eine Variable, die zunächst für
keinen Wert steht und deren Wert erst beim Lösen der Anfrage gefunden wird.
Gibt es mehrere passende Werte, wollen wir alle bekommen.

Genau das bietet Prolog.

= Dieselben Fragen in Prolog

In Prolog schreiben wir die Beziehung zwischen einem Taxon und seiner Gruppe
als Relation auf. `parent(dog, mammal)` lesen wir als "`dog` gehört direkt zu
`mammal`".

```prolog
parent(mammal,  animal).
parent(bird,    animal).
parent(fish,    animal).
parent(dog,     mammal).
parent(cat,     mammal).
parent(whale,   mammal).
parent(penguin, bird).
parent(eagle,   bird).
parent(salmon,  fish).
```

Die oberste Gruppe braucht keinen Sonderfall: Für `animal` gibt es einfach
keinen Eintrag. Die Vorfahren beschreiben wir mit zwei Regeln: `Y` ist ein
Vorfahre von `X`, wenn `X` direkt zu `Y` gehört, oder wenn `Y` ein Vorfahre der
Gruppe von `X` ist.

```prolog
ancestor(X, Y) :- parent(X, Y).
ancestor(X, Z) :- parent(X, Y), ancestor(Y, Z).
```

Das ist das ganze Programm. Die Fragen stellen wir als _Anfragen_. Großgeschriebene
Namen wie `X` sind Variablen, nach denen Prolog auflöst. Gibt es mehrere
Antworten, fordern wir mit `;` die nächste an.

#tabs(label: "Frage",
  tab("Lachs ein Fisch?")[
    ```prolog
    ?- ancestor(salmon, fish).
    true ;
    false.
    ```
    Prolog findet eine Begründung und meldet `true`. Fragen wir mit `;` nach
    einer weiteren, findet es keine mehr und meldet `false`.
  ],
  tab("Adler ein Tier?")[
    ```prolog
    ?- ancestor(eagle, animal).
    true ;
    false.
    ```
  ],
  tab("Welche Vögel?")[
    ```prolog
    ?- parent(X, bird).
    X = penguin ;
    X = eagle.
    ```
    Das ist die Gleichung ```haskell parent x == Just Bird```, nach `X`
    aufgelöst. Wir benutzen dieselbe Relation `parent`, nur mit der Variablen an
    der anderen Stelle.
  ],
  tab("Welche Tiere?")[
    ```prolog
    ?- ancestor(X, animal).
    X = mammal ;
    X = bird ;
    X = fish ;
    X = dog ;
    X = cat ;
    X = whale ;
    X = penguin ;
    X = eagle ;
    X = salmon ;
    false.
    ```
  ],
  tab("Wie Hunde?")[
    ```prolog
    ?- parent(dog, P), parent(X, P).
    P = mammal,
    X = dog ;
    P = mammal,
    X = cat ;
    P = mammal,
    X = whale.
    ```
    Das Komma verknüpft zwei Bedingungen mit "und": Erst wird die Gruppe `P`
    von `dog` gesucht, dann alle `X`, die direkt zu `P` gehören. Wie in
    Haskell ist `dog` selbst auch dabei.
  ],
)

Wo wir in Haskell `parent`, `ancestors`, `children`, `descendants` und
`isKindOf` gebraucht haben, genügen in Prolog die Relationen `parent` und
`ancestor`. Ob wir prüfen, nach oben oder nach unten suchen, entscheidet nur,
an welchen Stellen der Anfrage Variablen stehen.

#quiz(
  [Mit welcher Anfrage finden wir alle Gruppen, zu denen ein Pinguin gehört?],
  choice[`?- ancestor(X, penguin).`][Diese Anfrage sucht alle `X`, deren Vorfahre `penguin` ist. Da es keine gibt, antwortet Prolog `false`.],
  choice(correct: true)[`?- ancestor(penguin, Y).`][Genau: Prolog antwortet `Y = bird` und dann `Y = animal`. In Haskell hätten wir dafür `ancestors Penguin` gebraucht.],
  choice[`?- parent(penguin, Y).`][Das liefert nur die direkte Gruppe `bird`, nicht aber `animal`.],
)

#remark[
  Die Antworten kommen in einer festen Reihenfolge: zuerst alles, was die erste
  Regel von `ancestor` liefert, dann alles aus der zweiten. Wie Prolog dabei
  genau vorgeht, sehen wir uns in #xref("sld-trees") an.
]

= Eine Relation, viele Richtungen

Die Relation `parent` hat zwei Stellen, und an jeder kann in einer Anfrage ein
bekannter Wert oder eine Variable stehen. Das ergibt vier Arten, sie zu
benutzen:

#table(
  columns: 3,
  table.header([Anfrage], [Frage], [in Haskell]),
  [`?- parent(dog, Y).`], [Zu welcher Gruppe gehört `dog`?], [```haskell parent Dog```],
  [`?- parent(X, bird).`], [Welche Taxa gehören zu `bird`?], [```haskell children Bird```],
  [`?- parent(dog, mammal).`], [Gehört `dog` zu `mammal`?], [```haskell parent Dog == Just Mammal```],
  [`?- parent(X, Y).`], [Welche Paare stehen in Beziehung?], [
    ```haskell
    [(c, p) | c <- [minBound ..],
              Just p <- [parent c]]
    ```
  ],
)

Das gilt für jede Relation. Nehmen wir eine dreistellige Relation `r`. In
einer Anfrage schreiben wir bekannte Werte klein (`a`, `b`, `c`) und Variablen
groß (`X`, `Y`, `Z`). Die bekannten Werte sind die Eingaben, die Variablen die
Ausgaben:

#table(
  columns: 3,
  table.header([Anfrage], [Eingaben], [Ausgaben]),
  [`?- r(a, b, Z).`], [erste und zweite Stelle], [dritte Stelle],
  [`?- r(a, Y, c).`], [erste und dritte Stelle], [zweite Stelle],
  [`?- r(X, Y, c).`], [dritte Stelle], [erste und zweite Stelle],
  [`?- r(X, b, Z).`], [zweite Stelle], [erste und dritte Stelle],
  [`?- r(a, b, c).`], [alle drei Stellen], [keine: nur `true` oder `false`],
  [`?- r(X, Y, Z).`], [keine], [alle drei Stellen],
)

Mit drei Stellen, von denen jede bekannt oder unbekannt sein kann, gibt es
$2^3 = 8$ solche Muster. In Haskell bräuchten wir für jedes Muster eine eigene
Funktion, etwa `A -> B -> [C]` für die erste Zeile oder `C -> [(A, B)]` für die
dritte. Die Ergebnisse sind dabei Listen, denn eine Relation kann einer Eingabe
keinen, einen oder mehrere Werte zuordnen. In Prolog schreiben wir die Relation
einmal auf und haben damit alle acht Richtungen.

Die gewohnte Funktion ist also nur eine dieser Richtungen: die, bei der alle
Stellen bis auf die letzte bekannt sind. Viele Prädikate, die wir noch
kennenlernen, werden wir in mehrere Richtungen benutzen. Beim Lesen und
Schreiben eines Prädikats lohnt es sich darum, nicht zu fragen "Was berechnet
es?", sondern "Welche Werte stehen zueinander in Beziehung?".


#practice("prolog-variables")
