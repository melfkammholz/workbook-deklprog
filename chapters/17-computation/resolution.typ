Terme unifizieren können wir jetzt. Aber wie beweist Prolog damit eine Anfrage? Wir beginnen mit
einer vereinfachten Technik ohne Variablen und bauen dann die Unifikation ein.

= Das einfache Resolutionsprinzip

Eine Regel `L :- L1, ..., Ln.` ist eine Schlussfolgerung: Wenn `L1`, ..., `Ln` beweisbar sind,
dann ist auch `L` beweisbar. Diese Schlussregel heißt _Modus ponens_ oder
_Abtrennungsregel_. Sie geht von dem aus, was wir schon wissen.

Bei einer Anfrage ist es umgekehrt: Wir kennen das Ziel und suchen einen Beweis. Also
lesen wir die Regel rückwärts. Das ist das _einfache Resolutionsprinzip_:

#align(center)[
  Um `L` zu beweisen, suche eine Regel `L :- L1, ..., Ln.` \
  und beweise stattdessen `L1`, ..., `Ln`.
]

Ein Fakt ist eine Regel mit leerem Rumpf. Wenn wir ein Literal mit einem Fakt beweisen, bleibt
von ihm also nichts mehr übrig. Als Beispiel nehmen wir dieses Programm:

```prolog
ehemann(monika, herbert).
mutter(susanne, monika).
vater(susanne, herbert) :- ehemann(monika, herbert), mutter(susanne, monika).
```

Jede Zeile der folgenden Rechnung ist eine Anfrage, und jeder Schritt ersetzt ihr erstes Literal:

```prolog
?- vater(susanne, herbert).
?- ehemann(monika, herbert), mutter(susanne, monika).
?- mutter(susanne, monika).
?- .
```

Am Ende steht die _leere Anfrage_ `?- .`: Es ist nichts mehr zu beweisen. Eine Anfrage ist genau dann
beweisbar, wenn wir sie mit solchen Schritten auf die leere Anfrage zurückführen können.

= Mit Variablen: die SLD-Resolution

Das einfache Prinzip verlangt, dass das Literal *genau so* links in einer Regel steht. Regeln
mit Variablen helfen uns dann nicht weiter. Das folgende Programm beschreibt, welches Modul eines
Haskell-Projekts welches andere importiert. Ein Modul hängt von allen Modulen ab, die es direkt oder
über andere Module importiert:

```prolog
imports(main, parser).                           % (1)
imports(parser, lexer).                          % (2)
depends(X, Y) :- imports(X, Y).                  % (1)
depends(X, Z) :- imports(X, Y), depends(Y, Z).   % (2)
```

Die Nummern zählen für jedes Prädikat von vorne.

`depends(main, A)` steht nirgends in diesem Programm, aber die Köpfe der beiden Regeln von `depends`
können wir durch Einsetzen passend machen. Das ist genau die Aufgabe der Unifikation. Das _allgemeine
Resolutionsprinzip_, auch _SLD-Resolution_ genannt, verbindet beides.

Gegeben sei die Anfrage `?- A1, A2, ..., Am.`, und wir wählen das Literal `A1` aus. Ein
_SLD-Resolutionsschritt_ besteht aus vier Teilen:

+ *Klausel umbenennen.* Nimm eine Klausel `L :- L1, ..., Ln.` des Programms und gib ihren
  Variablen neue Namen. Bei einem Fakt ist $n = 0$.
+ *Unifizieren.* Berechne einen allgemeinsten Unifikator $sigma$ von `A1` und dem Kopf `L`. Gibt
  es keinen, dann ist mit dieser Klausel kein Schritt möglich.
+ *Ersetzen.* Ersetze `A1` durch den Rumpf `L1, ..., Ln`. Die übrigen Literale
  `A2, ..., Am` bleiben dahinter stehen.
+ *Anwenden.* Wende $sigma$ auf die *ganze* neue Anfrage an:
  $ "?-" sigma(L_1, ..., L_n, A_2, ..., A_m). $

Dafür schreiben wir kurz $G attach(tack.r, br: sigma) G'$, wenn $G$ die alte und $G'$ die neue Anfrage ist.

= Zwei Schritte im Detail

Wir starten mit `?- depends(main, A).` und nehmen Regel (2) von `depends`.

#steps(
  step(label: "Umbenennen")[
    Wir hängen an alle Variablen der Regel den Index 1 an:
    ```prolog
    depends(X1, Z1) :- imports(X1, Y1), depends(Y1, Z1).
    ```
  ],
  step(label: "Unifizieren")[
    Wir unifizieren das Literal `depends(main, A)` mit dem Kopf `depends(X1, Z1)`:
    $ sigma = {X_1 |-> "main", A |-> Z_1}. $
    Auch $Z_1 |-> A$ wäre möglich. Wir binden, wenn wir die Wahl haben, die Variable aus der
    Anfrage.
  ],
  step(label: "Ersetzen und anwenden")[
    Der Rumpf der Regel tritt an die Stelle des Literals, und $sigma$ macht aus `X1`
    überall `main`:
    ```prolog
    ?- imports(main, Y1), depends(Y1, Z1).
    ```
  ],
  step(label: "Der nächste Schritt")[
    Jetzt ist `imports(main, Y1)` an der Reihe. Es passt zum Fakt (1) von `imports`, mit
    $sigma = {Y_1 |-> "parser"}$. Der Rumpf ist leer, das Literal verschwindet also. Übrig
    bleibt der Rest der Anfrage, und auch dort wird $sigma$ angewendet:
    ```prolog
    ?- depends(parser, Z1).
    ```
    So kommt das Ergebnis des einen Literals beim nächsten an.
  ],
)

= Welches Literal?

Wir haben immer das erste Literal gewählt. Die SLD-Resolution schreibt das nicht vor: Eine
_Selektionsfunktion_ legt fest, welches Literal als Nächstes an der Reihe ist. Sie könnte
zum Beispiel auch immer das letzte nehmen. Prolog wählt immer das erste, und so machen wir es hier auch.

= Warum umbenennen?

Die Variablen einer Klausel stehen für beliebige Werte, `p(X).` und `p(X1).` bedeuten also dasselbe. Mit
dem `X` in einer Anfrage hat das `X` in der Klausel nichts zu tun, auch wenn es gleich heißt. Wer
nicht umbenennt, bringt beide durcheinander.

Ein Beispiel ist das Programm `p(X).` mit der Anfrage `?- p(f(X)).`. Der Fakt sagt, dass `p` für alles
gilt, die Anfrage ist also beweisbar.

- *Ohne Umbenennung* müssten wir `p(f(X))` und `p(X)` unifizieren. Das scheitert am
  Vorkommenstest.
- *Mit Umbenennung* unifizieren wir `p(f(X))` und `p(X1)`. Der allgemeinste Unifikator ist
  ${X_1 |-> f(X)}$.

Benenne deshalb die Variablen in *jedem* Schritt neu, auch wenn du dieselbe Regel noch einmal
verwendest. Am einfachsten zählst du den Index hoch.

#quiz(
  [Die Anfrage ist `?- q(X), r(X).`, und das Programm enthält den Fakt `q(a).`. Wie lautet die
   Anfrage nach dem Schritt mit diesem Fakt?],
  choice[`?- r(X).`][Der Unifikator ${X |-> a}$ muss auch auf den Rest der Anfrage angewendet werden.],
  choice(correct: true)[`?- r(a).`][`q(X)` verschwindet, weil der Rumpf des Fakts leer ist, und ${X |-> a}$ macht aus `r(X)` das Literal `r(a)`.],
  choice[`?- q(a), r(a).`][Das gewählte Literal wird durch den Rumpf der Klausel ersetzt, und der ist bei einem Fakt leer.],
)

#quiz(
  [Die Anfrage ist `?- p(X), s(X).`, und wir verwenden die Regel `p(X) :- q(X, Y).`. Welche Umbenennung
   ist in Ordnung?],
  choice[`p(X) :- q(X, Y1).`][`X` kommt schon in der Anfrage vor und muss auch umbenannt werden.],
  choice[`p(X1) :- q(X2, Y1).`][Beide Vorkommen von `X` in der Regel meinen dieselbe Variable. Sie müssen denselben neuen Namen bekommen.],
  choice(correct: true)[`p(X1) :- q(X1, Y1).`][Lauter neue Namen, und innerhalb der Regel überall derselbe für `X`.],
)

#practice(
  "modus-ponens",
  "resolution-simple",
  "resolution-provable",
  "sld-components",
  "selection-function",
  "sld-step",
  "rename-variables",
  "rename-essential",
)
