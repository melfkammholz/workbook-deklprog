Woraus besteht ein Prolog-Programm, wie rechnet Prolog damit, und was hat das
mit Logik zu tun? Als Beispiel dient wieder die Radtour aus
#xref("relationen-statt-funktionen"):

```prolog
segment(hauptbahnhof,     rathausplatz).
segment(hauptbahnhof,     alter_markt).
segment(schrevenpark,     rathausplatz).
segment(rathausplatz,     schlossgarten).
segment(alter_markt,      schlossgarten).
segment(schlossgarten,    kiellinie).
segment(holstein_stadion, schrevenpark).

reachable(Start, Goal) :- segment(Start, Goal).
reachable(Start, Goal) :-
    segment(Start, Via),
    reachable(Via, Goal).
```

= Rechnen heißt Schlussfolgern

Haskell rechnet, indem es Ausdrücke auswertet:
`reachablePlaces HolsteinStadion` wird so lange umgeformt, bis ein Wert dasteht. Prolog rechnet anders. Ein Prolog-Programm ist
eine Sammlung von Aussagen, die wir als wahr festlegen. Eine Anfrage ist eine
Aussage, von der wir wissen wollen, ob sie daraus _folgt_. Prolog versucht, sie
aus dem Programm herzuleiten. Das Berechnungsprinzip von Prolog ist also das
Schlussfolgern.

#steps(
  step(label: "Anfrage")[
    ```prolog
    ?- reachable(holstein_stadion, rathausplatz).
    ```
    Folgt die Aussage "`rathausplatz` ist von `holstein_stadion` aus erreichbar"
    aus dem Programm?
  ],
  step(label: "Erste Regel")[
    ```prolog
    reachable(Start, Goal) :- segment(Start, Goal).
    ```
    Mit `Start = holstein_stadion` und `Goal = rathausplatz` würde die Aussage
    folgen, wenn `segment(holstein_stadion, rathausplatz)` gilt. Diesen Fakt
    gibt es nicht. Die erste Regel hilft also nicht weiter.
  ],
  step(label: "Zweite Regel")[
    ```prolog
    reachable(Start, Goal) :-
        segment(Start, Via),
        reachable(Via, Goal).
    ```
    Mit `Start = holstein_stadion` und `Goal = rathausplatz` folgt die Aussage,
    wenn es ein `Via` gibt mit `segment(holstein_stadion, Via)` und
    `reachable(Via, rathausplatz)`. Der Fakt
    `segment(holstein_stadion, schrevenpark)` liefert `Via = schrevenpark`.
    Offen ist noch `reachable(schrevenpark, rathausplatz)`.
  ],
  step(label: "Teilziel")[
    ```prolog
    ?- reachable(schrevenpark, rathausplatz).
    ```
    Wieder die erste Regel, diesmal mit `Start = schrevenpark` und
    `Goal = rathausplatz`: Sie verlangt `segment(schrevenpark, rathausplatz)`,
    und das ist ein Fakt.
  ],
  step(label: "Ergebnis")[
    Aus `segment(schrevenpark, rathausplatz)` folgt
    `reachable(schrevenpark, rathausplatz)`. Zusammen mit
    `segment(holstein_stadion, schrevenpark)` folgt daraus
    `reachable(holstein_stadion, rathausplatz)`. Prolog antwortet `true`.
  ],
)

Bei einer Anfrage mit Variablen, etwa `?- reachable(holstein_stadion, X).`, läuft
es genauso.
Die Werte, die Prolog beim Herleiten für die Variablen einsetzt, sind dann die
Antwort. Die genauen Regeln dieses Verfahrens (Unifikation und SLD-Resolution)
lernen wir in #xref("sld-trees") kennen.

= Die Bausteine

Ein Prolog-Programm ist aus wenigen Bausteinen aufgebaut:

- *Atom:* ein Name, der mit einem Kleinbuchstaben beginnt, etwa `hauptbahnhof`
  oder `kiellinie`. Ein Atom steht für sich selbst, ähnlich wie ein Konstruktor
  ohne Argumente in Haskell (`Hauptbahnhof`). Es muss nirgends deklariert werden.
- *Variable:* ein Name, der mit einem Großbuchstaben beginnt, etwa `X` oder
  `Start`. Eine Variable steht zunächst für keinen Wert und bekommt erst beim
  Lösen einer Anfrage einen. Sie gilt nur innerhalb ihrer Klausel: Das `Start` der
  ersten `reachable`-Regel hat mit dem `Start` der zweiten nichts zu tun.
- *Aussage:* ein Name mit Argumenten in Klammern, etwa
  `segment(schlossgarten, kiellinie)` oder `reachable(Start, Goal)`. Eine
  Aussage kann gelten oder nicht. Sie hat keinen Wert:
  `segment(schlossgarten, kiellinie)` wird nicht zu `kiellinie` ausgewertet.
- *Fakt:* eine Aussage, die ohne Bedingung gilt, abgeschlossen mit einem Punkt:
  `segment(schlossgarten, kiellinie).`
- *Regel:* eine Aussage, die unter Bedingungen gilt. In
  `reachable(Start, Goal) :- segment(Start, Via), reachable(Via, Goal).`
  steht links von `:-` der _Kopf_, rechts der _Rumpf_. Der Kopf gilt, wenn alle
  Aussagen im Rumpf gelten.
- *Klausel:* ein Fakt oder eine Regel. Ein Fakt ist eine Regel ohne
  Bedingungen: `segment(schlossgarten, kiellinie).` bedeutet dasselbe wie
  `segment(schlossgarten, kiellinie) :- true.`
- *Prädikat:* alle Klauseln mit demselben Namen und derselben Anzahl an
  Argumenten, geschrieben als `Name/Stelligkeit`. Das Programm oben definiert
  `segment/2` mit sieben Klauseln und `reachable/2` mit zwei. Ein Prädikat
  beschreibt eine Relation: die Menge der Argumenttupel, für die es gilt.
- *Anfrage:* eine oder mehrere Aussagen nach `?-`, durch Kommas getrennt, etwa
  `?- segment(hauptbahnhof, X), segment(X, schlossgarten).` Prolog sucht Werte
  für die Variablen, sodass alle Aussagen aus dem Programm folgen.

Prädikate mit einem Argument beschreiben Eigenschaften. So könnten wir festhalten,
welche Orte Parks sind:

```prolog
park(schrevenpark).
park(schlossgarten).
```

Mit einem zweistelligen Prädikat ginge es auch, etwa `kind(schrevenpark, park).` Das
Prädikat `park/1` und das Atom `park` in diesem Fakt haben den gleichen Namen, aber
nichts miteinander zu tun. Prolog erkennt an der Stelle, was gemeint ist.

#quiz(
  [Was antwortet Prolog auf `?- segment(Hauptbahnhof, rathausplatz).`?],
  choice[`false`, weil es keinen Fakt `segment(Hauptbahnhof, rathausplatz)` gibt][`Hauptbahnhof` beginnt mit einem Großbuchstaben und ist darum eine Variable, kein Atom. Prolog sucht also passende Werte für sie.],
  choice[`true`, weil `segment(hauptbahnhof, rathausplatz)` ein Fakt ist][Prolog unterscheidet Groß- und Kleinschreibung. `Hauptbahnhof` ist eine Variable und nicht das Atom `hauptbahnhof`.],
  choice(correct: true)[`Hauptbahnhof = hauptbahnhof`, dann `Hauptbahnhof = schrevenpark`][`Hauptbahnhof` ist eine Variable, und die Anfrage fragt nach allen Orten mit einem direkten Abschnitt zum Rathausplatz. Der Name einer Variablen bedeutet Prolog nichts.],
)

#quiz(
  [Wie viele Klauseln und wie viele Prädikate hat das Programm vom Anfang der Lektion?],
  choice[2 Klauseln, 2 Prädikate][Jeder Fakt ist auch eine Klausel, nicht nur die Regeln.],
  choice(correct: true)[9 Klauseln, 2 Prädikate][Sieben Fakten und zwei Regeln. Sie bilden die Prädikate `segment/2` und `reachable/2`.],
  choice[9 Klauseln, 9 Prädikate][Ein Prädikat fasst alle Klauseln mit demselben Namen und derselben Stelligkeit zusammen.],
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
`reachable` bedeutet, mit $S$, $G$ und $V$ für `Start`, `Goal` und `Via`,

$ forall S, G, V: "segment"(S, V) and "reachable"(V, G) ==> "reachable"(S, G). $

Für jede Wahl der drei Orte gilt: Führt ein Abschnitt von $S$ nach $V$ und ist $G$
von $V$ aus erreichbar, dann ist $G$ auch von $S$ aus erreichbar. Ein Programm ist die
Konjunktion all seiner Klauseln: Jede einzelne soll gelten. Hat ein Prädikat
mehrere Regeln, so genügt es, wenn der Rumpf _einer_ davon gilt. So wirken sie
wie ein "oder".

Eine Anfrage mit Variablen fragt dagegen, ob es Werte _gibt_:
`?- reachable(X, kiellinie).` bedeutet "Gibt es ein $X$ mit
$"reachable"(X, "kiellinie")$?" Prolog antwortet nicht nur mit Ja, sondern nennt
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
