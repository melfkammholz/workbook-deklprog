#import "/chapters/17-computation/lib/term-tree.typ": n, term-trees

Prolog beweist Anfragen, indem es passende Werte für Variablen einsetzt. Wie das
genau geht, ist Thema dieses Kapitels. Dafür brauchen wir zwei Begriffe: Terme,
also das, womit Prolog rechnet, und Substitutionen, das Einsetzen.

= Terme

Sei $cal(X)$ eine Menge von Variablen. Die Menge der _Terme_ $T(cal(X))$ über
$cal(X)$ ist die kleinste Menge, die Folgendes enthält:

+ *Variablen* $x in cal(X)$, in Prolog großgeschrieben: `X`, `Xs`, `Monat`,
+ *Konstanten*, etwa `a`, `eagle`, `83` oder `[]`, und
+ *Strukturen* $f(t_1, ..., t_n)$, wobei $f$ ein _Funktor_ ist und
  $t_1, ..., t_n$ wieder Terme sind.

Die Definition ist induktiv. Aus Termen, die wir schon haben, bauen wir
größere. Einen Term können wir weiter als Baum zeichnen: Ein Funktor ist ein
innerer Knoten, seine Argumente sind die Kinder. Variablen und Konstanten haben
keine Argumente und sind die Blätter.

#align(center, diagram(term-trees(
  (tree: n($f$, n($X$), n($g$, n($a$), n($Y$))), caption: $f(X, g(a, Y))$),
  (tree: n(`parent`, n(`eagle`), n($P$)), caption: `parent(eagle, P)`),
  (tree: n(`[|]`, n($1$), n(`[|]`, n($2$), n($italic("Xs")$))), caption: `[1, 2|Xs]`),
)))

Das zweite Beispiel ist eigentlich eine Aussage, auch _Literal_ genannt. Sie ist
genauso aufgebaut wie ein Term, und wir behandeln sie hier auch so.

Das dritte Beispiel ist eine Liste. Die Schreibweise mit eckigen Klammern verdeckt,
dass auch Listen gewöhnliche Terme sind: `[1|Xs]` ist eine Struktur mit zwei
Argumenten, dem ersten Element `1` und der Restliste `Xs`. Der Funktor heißt in
SWI-Prolog `'[|]'` und entspricht dem `(:)` in Haskell. `[1, 2|Xs]` ist nur eine
Abkürzung für `[1|[2|Xs]]`.

#quiz(
  [Welche Kinder hat die Wurzel des Baums zu `[1, 2, 3]`?],
  choice[`1`, `2` und `3`][Das sind die Elemente der Liste. Der Funktor der Liste hat aber immer genau zwei Argumente.],
  choice(correct: true)[`1` und `[2, 3]`][Genau: das erste Element und die Restliste, denn `[1, 2, 3]` ist `[1|[2, 3]]`.],
  choice[`[1, 2]` und `3`][Dann läge die Liste links. Wie bei `(:)` steht links das erste Element und rechts die Restliste.],
)

= Substitutionen

Eine _Substitution_ ist eine Abbildung $sigma : cal(X) -> T(cal(X))$. Sie ordnet
jeder *Variablen* einen Term zu. Links vom Pfeil steht also immer eine Variable,
nie eine Konstante oder eine Struktur: ${X |-> f(a)}$ ist eine Substitution,
${a |-> X}$ und ${f(X) |-> a}$ sind keine.

Fast alle Variablen bildet eine Substitution auf sich selbst ab. Diese
Zuordnungen schreiben wir nicht auf, sondern nur die, die etwas verändern:
$ sigma = {X |-> g(Y), Y |-> 1} $
bedeutet $sigma(X) = g(Y)$, $sigma(Y) = 1$ und $sigma(v) = v$ für alle anderen
Variablen $v$. Insbesondere steht $X |-> X$ nie in der Menge, und die leere Menge
$emptyset$ ist die Substitution, die nichts verändert. Die Variablen, die
$sigma$ verändert, bilden den _Definitionsbereich_ $D(sigma)$, hier
$D(sigma) = {X, Y}$.

= Anwenden auf Terme

Bisher ist $sigma$ nur für Variablen erklärt. Auf einen beliebigen Term wenden wir
$sigma$ rekursiv an, indem wir den Baum von der Wurzel bis zu den Blättern
durchlaufen:

- Eine *Variable* $x$ wird durch $sigma(x)$ ersetzt.
- Eine *Konstante* $c$ bleibt gleich: $sigma(c) = c$.
- Bei einer *Struktur* bleibt der Funktor gleich, und wir wenden $sigma$ auf
  alle Argumente an: $sigma(f(t_1, ..., t_n)) = f(sigma(t_1), ..., sigma(t_n))$.

Verändert werden also nur Blätter, und zwar nur die Variablen unter ihnen. Wir
wenden die Substitution $sigma = {X |-> g(Y), Y |-> 1}$ auf $f(X, h(a, Y), X)$
an:

#steps(
  step(label: "Wurzel")[
    $f$ ist ein Funktor, also wandert $sigma$ in die drei Argumente:
    $ sigma(f(X, h(a, Y), X)) = f(sigma(X), sigma(h(a, Y)), sigma(X)) $
  ],
  step(label: "Struktur")[
    Auch $h$ ist ein Funktor, also geht es eine Ebene tiefer:
    $ f(sigma(X), h(sigma(a), sigma(Y)), sigma(X)) $
  ],
  step(label: "Blätter")[
    Jetzt steht $sigma$ nur noch vor Variablen und Konstanten. Wir setzen ein:
    $ f(g(Y), h(a, 1), g(Y)) $
    Beide Vorkommen von $X$ werden durch denselben Term ersetzt.
  ],
)

#align(center, diagram(term-trees(
  (tree: n($f$, n($X$, mark: true), n($h$, n($a$), n($Y$, mark: true)), n($X$, mark: true)), caption: $f(X, h(a, Y), X)$),
  (tree: n($f$, n($g$, n($Y$), mark: true), n($h$, n($a$), n($1$, mark: true)), n($g$, n($Y$), mark: true)), caption: $f(g(Y), h(a, 1), g(Y))$),
)))

Im Ergebnis kommt $Y$ noch vor, obwohl $sigma$ auch $Y$ ersetzt. Das ist richtig
so: Dieses $Y$ haben wir gerade erst eingesetzt. Eine Substitution wird *einmal*
angewendet, alle Variablen werden dabei gleichzeitig ersetzt. In das Eingesetzte
schauen wir nicht noch einmal hinein.

#quiz(
  [Was ist $sigma(g(X, Y))$ für $sigma = {X |-> Y, Y |-> X}$?],
  choice(correct: true)[$g(Y, X)$][Genau: Beide Variablen werden gleichzeitig ersetzt, die Substitution vertauscht sie.],
  choice[$g(X, X)$][Dafür hättest du erst $X$ durch $Y$ ersetzt und dann in das Ergebnis noch einmal eingesetzt. Die Variablen werden aber gleichzeitig ersetzt.],
  choice[Das ist keine Substitution, weil sie im Kreis läuft.][Jede Variable bekommt genau einen Term, mehr wird nicht verlangt. Im Kreis läuft nichts, denn wir wenden $sigma$ nur einmal an.],
)

Hier wandert $sigma$ Knoten für Knoten durch den Baum. Überlege vor jedem Klick, was als
Nächstes passiert: Bleibt der Knoten, oder wird er ersetzt?

#substitution("p(X, [Y|Xs], Z)", (X: "f(Y)", Y: "2", Xs: "[3]"))

#practice(
  "terms-definition",
  "terms-syntax",
  "substitution-definition",
  "substitution-apply",
  "substitution-stepwise",
  "substitution-welldefined",
)
