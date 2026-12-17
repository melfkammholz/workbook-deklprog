#import "@preview/diagraph:0.3.6"

In Haskell definieren wir Funktionen: Eine Funktion bildet jede Eingabe auf genau
ein Ergebnis ab, und sie wird immer in diese eine Richtung ausgewertet. In Prolog
definieren wir stattdessen _Relationen_: Wir legen fest, welche Objekte
zueinander in Beziehung stehen. Eine Relation hat keine Richtung. Was Eingabe
und was Ergebnis ist, entscheidet erst die Frage, die wir stellen.

Warum das nützlich ist, sehen wir an einem kleinen Beispiel.

= Eine Radtour durch Kiel

Wir planen eine Radtour. Die Pfeile zeigen, zwischen welchen Orten es in unserem
vereinfachten Netz einen direkten Abschnitt gibt und in welche Richtung wir ihn
fahren:

#align(center, diagram(diagraph.raw-render(
  ```dot
  digraph {
    ranksep=0.3;
    nodesep=0.3;
    node[shape=box, style=rounded];

    hauptbahnhof -> rathausplatz;
    hauptbahnhof -> alter_markt;
    schrevenpark -> rathausplatz;
    rathausplatz -> schlossgarten;
    alter_markt -> schlossgarten;
    schlossgarten -> kiellinie;
    holstein_stadion -> schrevenpark;
  }
  ```,
  labels: (
    "hauptbahnhof": [Hauptbahnhof],
    "rathausplatz": [Rathausplatz],
    "alter_markt": [Alter Markt],
    "schrevenpark": [Schrevenpark],
    "schlossgarten": [Schlossgarten],
    "kiellinie": [Kiellinie],
    "holstein_stadion": [Holstein-Stadion],
  ),
)))

In Haskell liegt es nahe, jedem Ort die Orte zuzuordnen, zu denen von dort ein
direkter Abschnitt führt. Das können mehrere sein oder, wie bei der Kiellinie,
gar keiner. Darum liefert `nextPlaces` eine Liste.

```haskell
data Place = Hauptbahnhof | Schrevenpark | Rathausplatz | AlterMarkt
           | Schlossgarten | Kiellinie | HolsteinStadion
  deriving (Show, Eq, Enum, Bounded)

nextPlaces :: Place -> [Place]
nextPlaces Hauptbahnhof    = [Rathausplatz, AlterMarkt]
nextPlaces Schrevenpark    = [Rathausplatz]
nextPlaces Rathausplatz    = [Schlossgarten]
nextPlaces AlterMarkt      = [Schlossgarten]
nextPlaces Schlossgarten   = [Kiellinie]
nextPlaces HolsteinStadion = [Schrevenpark]
nextPlaces Kiellinie       = []
```

Vorwärts zu fahren, ist einfach: Wir folgen der Funktion, bis es nicht mehr
weitergeht. Das endet, weil unser Netz keine Rundwege enthält. (Das Ergebnis
von `reachablePlaces` kann Duplikate enthalten.)

```haskell
reachablePlaces :: Place -> [Place]
reachablePlaces start =
  nextPlaces start ++ concatMap reachablePlaces (nextPlaces start)
```

Rückwärts zu suchen, ist schwieriger. `nextPlaces` lässt sich nicht rückwärts
ausführen. Also probieren wir _alle_ Orte durch und behalten die, von denen ein
direkter Abschnitt zu `goal` führt:

```haskell
previousPlaces :: Place -> [Place]
previousPlaces goal =
  [start | start <- [minBound .. maxBound], goal `elem` nextPlaces start]
```

Und für eine Ja/Nein-Frage brauchen wir noch eine Funktion:

```haskell
isReachable :: Place -> Place -> Bool
isReachable start goal = goal `elem` reachablePlaces start
```

= Fünf Fragen, viele Funktionen

Mit diesem Programm wollen wir ein paar Fragen beantworten.

#tabs(label: "Frage",
  tab("Direkt?")[
    Führt ein direkter Abschnitt vom Hauptbahnhof zum Rathausplatz?
    ```haskell
    ghci> Rathausplatz `elem` nextPlaces Hauptbahnhof
    True
    ```
  ],
  tab("Erreichbar?")[
    Kommen wir vom Holstein-Stadion zur Kiellinie?
    ```haskell
    ghci> isReachable HolsteinStadion Kiellinie
    True
    ```
  ],
  tab("Von wo?")[
    Von wo führt ein direkter Abschnitt zum Rathausplatz?
    ```haskell
    ghci> previousPlaces Rathausplatz
    [Hauptbahnhof,Schrevenpark]
    ```
  ],
  tab("Wohin?")[
    Wohin kommen wir vom Hauptbahnhof?
    ```haskell
    ghci> reachablePlaces Hauptbahnhof
    [Rathausplatz,AlterMarkt,Schlossgarten,Kiellinie,Schlossgarten,Kiellinie]
    ```
    Schlossgarten und Kiellinie kommen doppelt vor, denn zu beiden führen zwei
    Wege: einer über den Rathausplatz und einer über den Alten Markt.
  ],
  tab("Treffpunkt?")[
    Eine Person startet am Hauptbahnhof, eine am Holstein-Stadion. Wo können sie
    sich treffen?
    ```haskell
    ghci> [place | place <- reachablePlaces Hauptbahnhof, isReachable HolsteinStadion place]
    [Rathausplatz,Schlossgarten,Kiellinie,Schlossgarten,Kiellinie]
    ```
  ],
)

Jede Frage geht die Daten in eine andere Richtung durch, und für fast jede
Richtung haben wir eine eigene Funktion geschrieben. Dabei steckt das Wissen
nur an einer Stelle: in `nextPlaces`. Alles andere ist Code, der dieses Wissen
in die gewünschte Richtung umbaut.

#quiz(
  [Warum durchsucht `previousPlaces` alle Orte, statt `nextPlaces` einfach zu benutzen?],
  choice[Weil Listen-Comprehensions schneller sind][Um Geschwindigkeit geht es nicht. `previousPlaces` ist sogar langsam, weil es jeden Ort anfasst.],
  choice(correct: true)[Weil eine Funktion nur von der Eingabe zum Ergebnis ausgewertet werden kann][`nextPlaces` beantwortet "Wohin führt ein Abschnitt von `x`?", aber nicht "Von wo führt ein Abschnitt zu `x`?". Für die Umkehrung bleibt nur, alle Kandidaten auszuprobieren. Das geht hier nur, weil `Place` endlich ist und `Enum` und `Bounded` hat.],
  choice[Weil `nextPlaces` eine Liste liefert][Auch wenn von jedem Ort genau ein Abschnitt ausginge und `nextPlaces` den Typ `Place -> Place` hätte, könnten wir die Funktion nicht rückwärts auswerten.],
)

= Der Wunsch: nach `x` auflösen

Schön wäre es, wenn wir die Bedingung
```haskell Rathausplatz `elem` nextPlaces x```
einfach nach `x` auflösen könnten, so wie eine Gleichung in der Mathematik: "Für
welche `x` gilt das?" Dann bräuchten wir `previousPlaces` nicht.

In Haskell geht das nicht, denn jede Variable steht dort für einen festen Wert.
Bevor `nextPlaces x` ausgewertet wird, muss `x` schon bekannt sein. Was wir uns
wünschen, ist eine _freie logische Variable_: eine Variable, die zunächst für
keinen Wert steht und deren Wert erst beim Lösen der Anfrage gefunden wird.
Gibt es mehrere passende Werte, wollen wir alle bekommen.

Genau das bietet Prolog.

= Dieselben Fragen in Prolog

In Prolog schreiben wir die Beziehung zwischen Start und Ziel eines Abschnitts
als Relation auf. `segment(hauptbahnhof, rathausplatz)` lesen wir als "Vom
Hauptbahnhof führt ein direkter Abschnitt zum Rathausplatz".

```prolog
segment(hauptbahnhof,     rathausplatz).
segment(hauptbahnhof,     alter_markt).
segment(schrevenpark,     rathausplatz).
segment(rathausplatz,     schlossgarten).
segment(alter_markt,      schlossgarten).
segment(schlossgarten,    kiellinie).
segment(holstein_stadion, schrevenpark).
```

Die Kiellinie braucht keinen Sonderfall: Es gibt einfach keinen Eintrag, der
dort beginnt. Die Erreichbarkeit beschreiben wir mit zwei Regeln: `Goal` ist von
`Start` aus erreichbar, wenn ein direkter Abschnitt dorthin führt, oder wenn ein
Abschnitt zu einem Ort `Via` führt, von dem aus `Goal` erreichbar ist.

```prolog
reachable(Start, Goal) :- segment(Start, Goal).
reachable(Start, Goal) :-
    segment(Start, Via),
    reachable(Via, Goal).
```

Das ist das ganze Programm. Die Fragen stellen wir als _Anfragen_. Großgeschriebene
Namen wie `X` sind Variablen, nach denen Prolog auflöst. Gibt es mehrere
Antworten, fordern wir mit `;` die nächste an.

#tabs(label: "Frage",
  tab("Direkt?")[
    ```prolog
    ?- segment(hauptbahnhof, rathausplatz).
    true.
    ```
  ],
  tab("Erreichbar?")[
    ```prolog
    ?- reachable(holstein_stadion, kiellinie).
    true ;
    false.
    ```
    Prolog findet eine Begründung und meldet `true`. Fragen wir mit `;` nach
    einer weiteren, findet es keine mehr und meldet `false`.
  ],
  tab("Von wo?")[
    ```prolog
    ?- segment(X, rathausplatz).
    X = hauptbahnhof ;
    X = schrevenpark.
    ```
    Das ist die Bedingung ```haskell Rathausplatz `elem` nextPlaces x```, nach
    `X` aufgelöst. Wir benutzen dieselbe Relation `segment`, nur mit der
    Variablen an der anderen Stelle.
  ],
  tab("Wohin?")[
    ```prolog
    ?- reachable(hauptbahnhof, X).
    X = rathausplatz ;
    X = alter_markt ;
    X = schlossgarten ;
    X = kiellinie ;
    X = schlossgarten ;
    X = kiellinie ;
    false.
    ```
    Wie in Haskell erscheinen Schlossgarten und Kiellinie zweimal. Prolog liefert
    eine Antwort für jede Begründung, die es findet, und hier gibt es je eine über
    den Rathausplatz und eine über den Alten Markt.
  ],
  tab("Treffpunkt?")[
    ```prolog
    ?- reachable(hauptbahnhof, X), reachable(holstein_stadion, X).
    X = rathausplatz ;
    X = schlossgarten ;
    X = kiellinie ;
    X = schlossgarten ;
    X = kiellinie ;
    false.
    ```
    Das Komma verknüpft zwei Bedingungen mit "und". Weil in beiden dieselbe
    Variable `X` steht, muss es auch derselbe Ort sein.
  ],
)

Wo wir in Haskell `nextPlaces`, `reachablePlaces`, `previousPlaces` und
`isReachable` gebraucht haben, genügen in Prolog die Relationen `segment` und
`reachable`. Ob wir prüfen, vorwärts oder rückwärts suchen, entscheidet nur,
an welchen Stellen der Anfrage Variablen stehen.

#quiz(
  [Mit welcher Anfrage finden wir alle Orte, die wir vom Schrevenpark aus erreichen?],
  choice[`?- reachable(X, schrevenpark).`][Diese Anfrage sucht in die andere Richtung: alle Orte, von denen aus wir zum Schrevenpark kommen. Prolog antwortet `X = holstein_stadion`.],
  choice(correct: true)[`?- reachable(schrevenpark, Y).`][Prolog antwortet `Y = rathausplatz`, dann `Y = schlossgarten` und dann `Y = kiellinie`. In Haskell hätten wir dafür `reachablePlaces Schrevenpark` gebraucht.],
  choice[`?- segment(schrevenpark, Y).`][Das liefert nur das direkte Ziel `rathausplatz`, nicht aber `schlossgarten` und `kiellinie`.],
)

#remark[
  Die Antworten kommen in einer festen Reihenfolge: zuerst alles, was die erste
  Regel von `reachable` liefert, dann alles aus der zweiten. Wie Prolog dabei
  genau vorgeht, sehen wir uns in #xref("sld-trees") an.
]

= Eine Relation, viele Richtungen

Die Relation `segment` hat zwei Stellen, und an jeder kann in einer Anfrage ein
bekannter Wert oder eine Variable stehen. Das ergibt vier Arten, sie zu
benutzen:

#table(
  columns: 2,
  table.header([Anfrage], [in Haskell]),
  [`?- segment(schrevenpark, Y).` \ Wohin führt ein Abschnitt vom Schrevenpark?], [```haskell nextPlaces Schrevenpark```],
  [`?- segment(X, rathausplatz).` \ Von wo führt ein Abschnitt zum Rathausplatz?], [```haskell previousPlaces Rathausplatz```],
  [`?- segment(schlossgarten, kiellinie).` \ Führt ein Abschnitt vom Schlossgarten zur Kiellinie?], [```haskell Kiellinie `elem` ``` \ ```haskell nextPlaces Schlossgarten```],
  [`?- segment(X, Y).` \ Welche Paare stehen in Beziehung?], [```haskell [(x, y) | x <- [minBound ..],``` \ ```haskell y <- nextPlaces x]```],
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
