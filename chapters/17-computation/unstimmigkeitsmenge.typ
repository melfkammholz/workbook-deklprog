#import "/chapters/17-computation/lib/term-tree.typ": n, term-trees

Um zwei Terme gleich zu machen, müssen wir zuerst wissen, wo sie sich unterscheiden.
Dazu legen wir die beiden Bäume übereinander und suchen die erste Stelle, an der
sie nicht übereinstimmen.

= Zwei Terme vergleichen

Wir vergleichen $f(a, g(X, b), Y)$ und $f(a, g(h(Z), b), c)$:

#align(center, diagram(term-trees(
  (tree: n($f$, n($a$), n($g$, n($X$, mark: true), n($b$)), n($Y$)), caption: $f(a, g(X, b), Y)$),
  (tree: n($f$, n($a$), n($g$, n($h$, n($Z$), mark: true), n($b$)), n($c$)), caption: $f(a, g(h(Z), b), c)$),
)))

Wir gehen beide Bäume gleichzeitig durch, immer erst einen Knoten und dann seine
Kinder von links nach rechts. An der Wurzel steht beide Male $f$ mit drei Kindern,
das erste Kind ist beide Male $a$, und das zweite beginnt beide Male mit $g$. Darunter
treffen $X$ und $h(Z)$ aufeinander. Hier hören wir auf. Die _Unstimmigkeitsmenge_
(englisch _disagreement set_) enthält die beiden *Teilterme*, die an dieser Stelle
stehen:
$ "ds"(f(a, g(X, b), Y), f(a, g(h(Z), b), c)) = {X, h(Z)}. $

Ohne Bäume geht es auch. Schreibe die Terme untereinander, sodass gleiche Teile
übereinander stehen, und lies von links nach rechts:

```text
f(a, g( X  , b), Y)
f(a, g(h(Z), b), c)
       ^^^^
```

Auch $Y$ und $c$ sind verschieden. Sie gehören trotzdem nicht in die Menge, denn es
zählt nur die *erste* Stelle.

= Definition

Für Terme $t$ und $t'$ ist $"ds"(t, t')$ definiert durch:

+ Ist $t = t'$, dann ist $"ds"(t, t') = emptyset$.
+ Ist $t$ oder $t'$ eine Variable und $t != t'$, dann ist $"ds"(t, t') = {t, t'}$.
+ Sind $t = f(t_1, ..., t_n)$ und $t' = g(s_1, ..., s_m)$ mit $n, m >= 0$, dann
  - ist $"ds"(t, t') = {t, t'}$, falls $f != g$ oder $n != m$, und
  - sonst $"ds"(t, t') = "ds"(t_k, s_k)$, wobei $k$ die erste Stelle mit
    $t_k != s_k$ ist.

Konstanten sind hier Strukturen ohne Argumente ($n = 0$). Solange die Funktoren
übereinstimmen, steigen wir also ab. Darum ist zum Beispiel
$"ds"(f(g(1)), f(g(2))) = {1, 2}$ und nicht ${g(1), g(2)}$.

Die Unstimmigkeitsmenge ist entweder leer, dann sind die Terme gleich, oder sie
enthält genau zwei Terme. Die Reihenfolge spielt keine Rolle, es ist eine Menge.

= Was sagt uns die Unstimmigkeitsmenge?

An der gefundenen Stelle müssen wir etwas tun, damit die Terme gleich werden. Es
gibt drei Fälle:

#align(center, table(
  columns: 3,
  align: left,
  table.header([An der Stelle stehen], [Beispiel], [Was tun?]),
  [Variable und anderer Term], [${X, h(Z)}$],
  [Wir binden die Variable an den Term: $X |-> h(Z)$.],
  [zwei verschiedene Variablen], [${X, Y}$],
  [Wir binden eine an die andere. Die Richtung ist egal. Wir
   nehmen in der Regel die Variable aus dem linken Term: $X |-> Y$.],
  [keine Variable], [${a, b}$, ${g(X), h(X)}$],
  [Nichts hilft. Eine Substitution verändert weder Konstanten noch Funktoren. Die
   Terme sind nicht unifizierbar.],
))

Im ersten Fall gibt es eine Ausnahme: Kommt die Variable selbst in dem Term vor, wie
bei ${X, f(X)}$, dann hilft auch das Binden nicht. Darum kümmern wir uns in
#xref("unifikationsalgorithmus").

#quiz(
  [Was ist $"ds"(p(g(X), Y), p(g(a), b))$?],
  choice[${g(X), g(a)}$][Die Funktoren an dieser Stelle sind gleich, beide Male $g$ mit einem Argument. Wir steigen also weiter ab.],
  choice(correct: true)[${X, a}$][Genau: Unter $p$ und $g$ ist das die erste Stelle, an der sich die Terme unterscheiden.],
  choice[${X, a, Y, b}$][Es zählt nur die erste Stelle. Die Menge hat nie mehr als zwei Elemente.],
)

#quiz(
  [Was ist die Unstimmigkeitsmenge von `[1, 2]` und `[1|Xs]`?],
  choice[`{2, Xs}`][`Xs` ist die Restliste, kein Element. Schreibe `[1, 2]` als `[1|[2]]` und vergleiche dann.],
  choice(correct: true)[`{[2], Xs}`][Genau: `[1, 2]` ist `[1|[2]]`. Die ersten Elemente sind gleich, danach treffen die Restlisten aufeinander.],
  choice[`{[1, 2], [1|Xs]}`][Beide Listen haben an der Wurzel denselben Funktor mit zwei Argumenten. Wir steigen also ab.],
)

Hier gehen wir zwei Terme gemeinsam durch, bis wir auf die Unstimmigkeit treffen. Suche sie erst
selbst und klicke dann weiter.

#disagreement(
  ("f(g(a, X), h(Y, b))", "f(g(a, X), h(c, Z))"),
  ("p([1, 2|Xs], b)", "p([1, 2, 3], Y)"),
  ("q(X, g(a, b))", "q(X, g(a))"),
)

#practice("disagreement-set", "disagreement-check", "ds-check-g", "ds-empty", "unify-list-lengths")
