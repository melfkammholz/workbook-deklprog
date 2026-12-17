#import "@preview/cetz:0.5.3"

#let qq = math.op("?-")
#let cd = math.op(":-")

Oft passen mehrere Klauseln zum gewählten Literal, und jede führt zu einer anderen
Anfrage. Ein _SLD-Baum_ stellt alle diese SLD-Resolutionsschritte graphisch dar:

- Die *Knoten* sind mit Anfragen beschriftet, die Wurzel mit der Anfrage, die wir beweisen
  wollen.
- Jede *Kante* ist ein SLD-Resolutionsschritt. Ein Knoten hat für jede Klausel, deren
  Kopf zum ersten Literal passt, genau ein Kind.
- Die *Reihenfolge* der Kinder ist die Reihenfolge der Klauseln im Programm.

= Von einem Knoten zu seinen Kindern

Das Bild zeigt einen Ausschnitt eines SLD-Baums. Betrachte es parallel zu den Schritten
darunter.

#align(center, diagram(cetz.canvas({
  import cetz.draw: *

  set-style(mark: (end: ">"))

  content((0, 0), [$qq ...$], padding: 0.5em, name: "query0")
  content((0, -2), [$qq L_1, ..., L_n.$], padding: 0.5em, name: "query1")
  content((-5, -5), [$qq ...$], padding: 0.5em, name: "query2")
  content((0, -5), [$qq phi(R_1, ..., R_m, L_2, ..., L_n).$], padding: 0.5em, name: "query3")
  content((5, -5), [$qq ...$], padding: 0.5em, name: "query4")
  content((0, -7), [$qq ...$], padding: 0.5em, name: "query6")

  line("query0", "query1", stroke: (dash: "dotted"))

  line("query1", "query3", name: "step")
  content("step.mid", padding: 0.5em, anchor: "west", [$K cd R_1, ..., R_m$ \ $phi = "mgu"(L_1, K)$])

  bezier("query1.west", "query2.north", (-4.5, -2), stroke: (dash: "dotted"))
  bezier("query1.east", "query4.north", (4.5, -2), stroke: (dash: "dotted"))

  line("query3", "query6", stroke: (dash: "dotted"))
})))

Für einen Knoten, der mit der Anfrage $qq L_1, ..., L_n.$ beschriftet ist, gehen wir
wie folgt vor.

+ *Fertig?* Ist $n = 0$, die Anfrage also $qq .$, dann haben wir einen Beweis gefunden.
  Wir schreiben die Lösung an das Blatt und machen mit Schritt 5 weiter, um weitere
  Lösungen zu finden.
+ *Literal wählen.* Nach der Auswertungsstrategie von Prolog wählen wir das erste
  Literal $L_1$ aus und versuchen, es zu beweisen.
+ *Klausel wählen.* Wir schauen uns die Klauseln der Reihe nach an und benennen die
  Variablen der nächsten Klausel $K cd R_1, ..., R_m.$ ($m >= 0$) frisch um.
+ *Unifizieren.* Sind $L_1$ und der Kopf $K$ unifizierbar, mit dem allgemeinsten Unifikator
  $phi = "mgu"(L_1, K)$, dann ...
  - ersetzen wir $L_1$ durch die rechte Seite $R_1, ..., R_m$,
  - wenden $phi$ auf die neue Anfrage an, also $qq phi(R_1, ..., R_m, L_2, ..., L_n).$,
  - zeichnen eine Kante zu diesem neuen Knoten und schreiben die umbenannte Klausel und
    $phi$ an die Kante, und
  - machen bei dem neuen Knoten mit Schritt 1 weiter.
  Sind sie nicht unifizierbar, dann zeichnen wir nichts und nehmen die nächste Klausel.
+ *Backtracken.* Passt keine weitere Klausel, dann gehen wir zur zuvor bearbeiteten
  Anfrage zurück und versuchen dort, mit der nächsten noch nicht ausprobierten Klausel
  einen alternativen Beweis zu finden. Im Bild ist das durch die rechteste Kante
  angedeutet.

Hat ein Knoten mit einer nicht leeren Anfrage gar keine Kinder, dann ist er eine Sackgasse. Wir
markieren ihn als _Fehlschlag_.

= Ein vollständiger SLD-Baum

Wir nehmen das Programm aus #xref("resolution") und suchen alle Module, von denen
`main` abhängt:

#let program = ```prolog
imports(main, parser).                           % (1)
imports(parser, lexer).                          % (2)
depends(X, Y) :- imports(X, Y).                  % (1)
depends(X, Z) :- imports(X, Y), depends(Y, Z).   % (2)
```
#program

An den Kanten stehen hier aus Platzgründen nur die Nummer der Klausel und der Unifikator. Die
Nummern zählen für jedes Prädikat von vorne: (1) an einem Schritt mit `depends` ist die erste Klausel
von `depends`. Die Variablen der Regeln haben wir in jedem Schritt mit einem neuen Index versehen. Das
ausgewählte Literal ist hinterlegt, Lösungen sind grün, und ein Fehlschlag ist rot und heißt `no rule`.

#sld-tree(program: program, ```sld
?- depends(main, A).
  | depends(X1, Y1) :- imports(X1, Y1).
  | {X1 |-> main, A |-> Y1}
  ?- imports(main, Y1).
    | imports(main, parser).
    | {Y1 |-> parser}
    ?- .                                        {A |-> parser}
  | depends(X2, Z2) :- imports(X2, Y2), depends(Y2, Z2).
  | {X2 |-> main, A |-> Z2}
  ?- imports(main, Y2), depends(Y2, Z2).
    | imports(main, parser).
    | {Y2 |-> parser}
    ?- depends(parser, Z2).
      | depends(X3, Y3) :- imports(X3, Y3).
      | {X3 |-> parser, Z2 |-> Y3}
      ?- imports(parser, Y3).
        | imports(parser, lexer).
        | {Y3 |-> lexer}
        ?- .                                    {A |-> lexer}
      | depends(X4, Z4) :- imports(X4, Y4), depends(Y4, Z4).
      | {X4 |-> parser, Z2 |-> Z4}
      ?- imports(parser, Y4), depends(Y4, Z4).
        | imports(parser, lexer).
        | {Y4 |-> lexer}
        ?- depends(lexer, Z4).
          | depends(X5, Y5) :- imports(X5, Y5).
          | {X5 |-> lexer, Z4 |-> Y5}
          ?- imports(lexer, Y5).
            | no rule
          | depends(X6, Z6) :- imports(X6, Y6), depends(Y6, Z6).
          | {X6 |-> lexer, Z4 |-> Z6}
          ?- imports(lexer, Y6), depends(Y6, Z6).
            | no rule
```)

So ist der Baum entstanden:

#steps(
  step(label: "Die Wurzel")[
    `depends(main, A)` passt zu den Köpfen beider Regeln von `depends`. Die Wurzel hat also
    zwei Kinder, das linke mit Regel (1), weil sie im Programm zuerst steht.
  ],
  step(label: "Der linke Ast")[
    Prolog steigt zuerst ganz in den linken Ast ab. `imports(main, Y1)` passt nur
    zum Fakt (1) von `imports`. Danach ist die Anfrage leer: Das ist die erste Lösung, `parser`.
  ],
  step(label: "Zurück zur Wurzel")[
    Für `imports(main, Y1)` gibt es keine weitere Klausel, also geht es zurück zur Wurzel
    und dort weiter mit Regel (2). Aus einem Literal werden zwei. Das erste,
    `imports(main, Y2)`, liefert ${Y_2 |-> "parser"}$, und das zweite wird dadurch zu
    `depends(parser, Z2)`.
  ],
  step(label: "Dasselbe eine Ebene höher")[
    `depends(parser, Z2)` passt wieder zu beiden Regeln. Mit Regel (1) finden wir die zweite
    Lösung, `lexer`.
  ],
  step(label: "Die Sackgassen")[
    Mit Regel (2) suchen wir noch Module, von denen `lexer` abhängt. Es gibt aber keinen Fakt
    `imports(lexer, ...)`. Beide Äste enden mit einem Fehlschlag, und danach ist nichts mehr zu
    probieren.
  ],
)

Prolog baut diesen Baum nicht wirklich auf, sondern durchläuft ihn mit einer Tiefensuche von links nach
rechts. Die Lösungen erscheinen deshalb in der Reihenfolge, in der die Blätter von links nach
rechts stehen:

```prolog
?- depends(main, A).
A = parser ;
A = lexer ;
false.
```

Das `false` am Ende sagt, dass Prolog nach der letzten Lösung noch gesucht, aber nichts mehr gefunden hat.

= Worauf du achten solltest

- Wähle immer das *erste* Literal, auch wenn ein anderes leichter aussieht.
- Wende den Unifikator auf die *ganze* Anfrage an, nicht nur auf den neuen Rumpf.
- Zeichne auch die Sackgassen. Sie gehören zum SLD-Baum.
- Der Kopf einer Klausel muss zum Literal *unifizierbar* sein. Derselbe Prädikatname allein reicht
  nicht: `imports(parser, lexer).` ist kein Kind von `?- imports(main, Y1).`.

Wie wir die Lösungen an den Blättern berechnen, sehen wir in #xref("sld-loesungen").

#quiz(
  [Das Programm besteht aus `q(a).`, `q(b).` und `r(b).`. Wie viele Kinder hat die Wurzel des
   SLD-Baums zu `?- q(X), r(X).`?],
  choice[eins][Dass `r(a)` nicht beweisbar ist, zeigt sich erst eine Ebene tiefer. Bei der Wurzel zählt nur das erste Literal `q(X)`.],
  choice(correct: true)[zwei][`q(X)` passt zu `q(a).` und zu `q(b).`. Der Ast mit `q(a).` ist eine Sackgasse, gehört aber zum Baum.],
  choice[drei][`r(b).` passt nicht zum ersten Literal `q(X)`. `r(X)` kommt erst später an die Reihe.],
)

#practice(
  "sld-structure",
  "child-order",
  "backtracking-role",
)
