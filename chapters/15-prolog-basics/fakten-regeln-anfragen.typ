In #xref("relationen-statt-funktionen") haben wir ein erstes Prolog-Programm
gesehen. Hier sehen wir uns an, woraus ein Prolog-Programm besteht, wie Prolog
damit rechnet und was das mit Logik zu tun hat. Zur Erinnerung das Programm:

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

ancestor(X, Y) :- parent(X, Y).
ancestor(X, Z) :- parent(X, Y), ancestor(Y, Z).
```

= Rechnen heißt Schlussfolgern

Haskell rechnet, indem es Ausdrücke auswertet: `ancestors Eagle` wird so lange
umgeformt, bis ein Wert dasteht. Prolog rechnet anders. Ein Prolog-Programm ist
eine Sammlung von Aussagen, die wir als wahr festlegen. Eine Anfrage ist eine
Aussage, von der wir wissen wollen, ob sie daraus _folgt_. Prolog versucht, sie
aus dem Programm herzuleiten. Das Berechnungsprinzip von Prolog ist also das
Schlussfolgern.

#steps(
  step(label: "Anfrage")[
    ```prolog
    ?- ancestor(eagle, animal).
    ```
    Folgt die Aussage "`animal` ist ein Vorfahre von `eagle`" aus dem Programm?
  ],
  step(label: "Erste Regel")[
    ```prolog
    ancestor(X, Y) :- parent(X, Y).
    ```
    Mit `X = eagle` und `Y = animal` würde die Aussage folgen, wenn
    `parent(eagle, animal)` gilt. Diesen Fakt gibt es nicht. Die erste Regel
    hilft also nicht weiter.
  ],
  step(label: "Zweite Regel")[
    ```prolog
    ancestor(X, Z) :- parent(X, Y), ancestor(Y, Z).
    ```
    Mit `X = eagle` und `Z = animal` folgt die Aussage, wenn es ein `Y` gibt mit
    `parent(eagle, Y)` und `ancestor(Y, animal)`. Der Fakt `parent(eagle, bird)`
    liefert `Y = bird`. Offen ist noch `ancestor(bird, animal)`.
  ],
  step(label: "Teilziel")[
    ```prolog
    ?- ancestor(bird, animal).
    ```
    Wieder die erste Regel, diesmal mit `X = bird` und `Y = animal`: Sie
    verlangt `parent(bird, animal)`, und das ist ein Fakt.
  ],
  step(label: "Ergebnis")[
    Aus `parent(bird, animal)` folgt `ancestor(bird, animal)`. Zusammen mit
    `parent(eagle, bird)` folgt daraus `ancestor(eagle, animal)`. Prolog
    antwortet `true`.
  ],
)

Bei einer Anfrage mit Variablen, etwa `?- ancestor(eagle, Z).`, läuft es genauso.
Die Werte, die Prolog beim Herleiten für die Variablen einsetzt, sind dann die
Antwort. Die genauen Regeln dieses Verfahrens (Unifikation und SLD-Resolution)
lernen wir in #xref("sld-trees") kennen.

= Die Bausteine

Ein Prolog-Programm ist aus wenigen Bausteinen aufgebaut:

- *Atom:* ein Name, der mit einem Kleinbuchstaben beginnt, etwa `dog`, `mammal`
  oder `animal`. Ein Atom steht für sich selbst, ähnlich wie ein Konstruktor ohne
  Argumente in Haskell (`Dog`). Es muss nirgends deklariert werden.
- *Variable:* ein Name, der mit einem Großbuchstaben beginnt, etwa `X` oder
  `Group`. Eine Variable steht zunächst für keinen Wert und bekommt erst beim
  Lösen einer Anfrage einen. Sie gilt nur innerhalb ihrer Klausel: Das `X` der
  ersten `ancestor`-Regel hat mit dem `X` der zweiten nichts zu tun.
- *Aussage:* ein Name mit Argumenten in Klammern, etwa `parent(dog, mammal)`
  oder `ancestor(X, Z)`. Eine Aussage kann gelten oder nicht. Sie hat keinen
  Wert: `parent(dog, mammal)` wird nicht zu `mammal` ausgewertet.
- *Fakt:* eine Aussage, die ohne Bedingung gilt, abgeschlossen mit einem Punkt:
  `parent(dog, mammal).`
- *Regel:* eine Aussage, die unter Bedingungen gilt. In
  `ancestor(X, Z) :- parent(X, Y), ancestor(Y, Z).` steht links von `:-` der
  _Kopf_, rechts der _Rumpf_. Der Kopf gilt, wenn alle Aussagen im Rumpf gelten.
- *Klausel:* ein Fakt oder eine Regel. Ein Fakt ist eine Regel ohne
  Bedingungen: `parent(dog, mammal).` bedeutet dasselbe wie
  `parent(dog, mammal) :- true.`
- *Prädikat:* alle Klauseln mit demselben Namen und derselben Anzahl an
  Argumenten, geschrieben als `Name/Stelligkeit`. Das Programm oben definiert
  `parent/2` mit neun Klauseln und `ancestor/2` mit zwei. Ein Prädikat
  beschreibt eine Relation: die Menge der Argumenttupel, für die es gilt.
- *Anfrage:* eine oder mehrere Aussagen nach `?-`, durch Kommas getrennt, etwa
  `?- parent(dog, P), parent(X, P).` Prolog sucht Werte für die Variablen, sodass
  alle Aussagen aus dem Programm folgen.

Prädikate mit einem Argument beschreiben Eigenschaften. So könnten wir die Vögel
auch direkt aufzählen:

```prolog
bird(penguin).
bird(eagle).
```

Das Prädikat `bird/1` und das Atom `bird` in `parent(penguin, bird)` haben den
gleichen Namen, aber nichts miteinander zu tun. Prolog erkennt an der Stelle, was
gemeint ist.

#quiz(
  [Was antwortet Prolog auf `?- parent(Dog, mammal).`?],
  choice[`false`, weil es keinen Fakt `parent(Dog, mammal)` gibt][`Dog` beginnt mit einem Großbuchstaben und ist darum eine Variable, kein Atom. Prolog sucht also passende Werte für sie.],
  choice[`true`, weil `parent(dog, mammal)` ein Fakt ist][Prolog unterscheidet Groß- und Kleinschreibung. `Dog` ist eine Variable und nicht das Atom `dog`.],
  choice(correct: true)[`Dog = dog`, dann `Dog = cat`, dann `Dog = whale`][Genau: `Dog` ist eine Variable, und die Anfrage fragt nach allen Säugetieren. Der Name einer Variablen bedeutet Prolog nichts.],
)

#quiz(
  [Wie viele Klauseln und wie viele Prädikate hat das Programm oben (ohne `bird`)?],
  choice[2 Klauseln, 2 Prädikate][Jeder Fakt ist auch eine Klausel, nicht nur die Regeln.],
  choice(correct: true)[11 Klauseln, 2 Prädikate][Genau: neun Fakten und zwei Regeln. Sie bilden die Prädikate `parent/2` und `ancestor/2`.],
  choice[11 Klauseln, 11 Prädikate][Ein Prädikat fasst alle Klauseln mit demselben Namen und derselben Stelligkeit zusammen.],
)

= Prolog und Logik

Eine Regel ist eine logische Implikation, nur rückwärts aufgeschrieben. Die
Aussage "Wenn $A$ und $B$ gelten, dann gilt $C$", also
$ A and B ==> C, $
schreiben wir in Prolog als

```prolog
c :- a, b.
```

Die Namen schreiben wir dabei klein, denn großgeschrieben wären sie Variablen.
Das Zeichen `:-` entspricht also dem Pfeil $<==$, gelesen "gilt, wenn", und das
Komma entspricht $and$. Ein Fakt `c.` sagt, dass $C$ ohne Bedingung gilt.

Die Variablen einer Klausel sind allquantifiziert. Die zweite Regel von
`ancestor` bedeutet

$ forall X, Y, Z: "parent"(X, Y) and "ancestor"(Y, Z) ==> "ancestor"(X, Z). $

Für jede Wahl von `X`, `Y` und `Z` gilt: Gehört `X` direkt zu `Y` und ist `Z`
ein Vorfahre von `Y`, dann ist `Z` ein Vorfahre von `X`. Ein Programm ist die
Konjunktion all seiner Klauseln: Jede einzelne soll gelten. Hat ein Prädikat
mehrere Regeln, so genügt es, wenn der Rumpf _einer_ davon gilt. So wirken sie
wie ein "oder".

Eine Anfrage mit Variablen fragt dagegen, ob es Werte _gibt_:
`?- ancestor(X, animal).` bedeutet "Gibt es ein $X$ mit
$"ancestor"(X, "animal")$?" Prolog antwortet nicht nur mit Ja, sondern nennt
auch die Werte.

#remark[
  Nicht jede Formel der Logik lässt sich so aufschreiben. Im Kopf einer Regel
  steht genau eine Aussage, und im Rumpf stehen nur Aussagen, die mit $and$
  verknüpft sind. Welche Formeln dadurch herausfallen, überlegst du dir in
  #xref("fol-subset").
]

#practice(
  "prolog-principle",
  "prolog-rule-statement",
  "prolog-logic-syntax",
  "fol-subset",
  "fact-rule-terms",
)
