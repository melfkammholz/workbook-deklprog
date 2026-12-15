Den Unifikationsalgorithmus führen wir oft intuitiv aus: Wir suchen in den
Ausgangstermen die Stellen, an denen Variablen auf Terme stoßen, und schreiben die
Zuordnungen hin. Das geht schnell und oft schief. Wer den Algorithmus Schritt für Schritt
ausführt, macht die folgenden Fehler nicht.

= Fehler 1: Mit den Ausgangstermen weiterrechnen

Als Unifikator für $t_0 = f(1, Y)$ und $t_1 = f(X, [X|R])$ wird oft
$ sigma = { X |-> 1, Y |-> [X|R] } $
angegeben. Das ist falsch, denn
$ sigma(f(1, Y)) = f(1, [X|R]) != f(1, [1|R]) = sigma(f(X, [X|R])). $
Auf der linken Seite könnten wir $sigma$ zwar noch einmal anwenden und bekämen den richtigen
Term. Ein Unifikator muss die Terme aber schon bei *einmaligem* Anwenden gleich machen.

Mit der Tabelle aus #xref("unifikationsalgorithmus") passiert das nicht:
#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
    [$0$], [$emptyset$], [$f(1,Y)$], [$f(X, [X|R])$], [${1, X}$],
    [$1$], [${X |-> 1}$], [$f(1,Y)$], [$f(1, [1|R])$], [${Y,[1|R]}$],
    [$2$], [${X |-> 1, Y |-> [1|R]}$], [$f(1,[1|R])$], [$f(1, [1|R])$], [$emptyset$],
  )
]
In der Zeile $k = 1$ kommt $[X|R]$ gar nicht mehr vor, dort steht schon $[1|R]$. Der Fehler
entsteht, wenn wir die zweite Unstimmigkeit in $t_0$ und $t_1$ suchen statt in
$sigma_1 (t_0)$ und $sigma_1 (t_1)$.

*Woran du denken kannst:* Bevor du eine Zuordnung wie $Y |-> [X|R]$ hinschreibst, schau auf
ihre rechte Seite. Kommt dort eine Variable vor, die schon gebunden ist (hier $X$), dann
ersetze sie.

= Fehler 2: Alte Zuordnungen nicht aktualisieren

Der umgekehrte Fall: Die neue Zuordnung ist richtig, aber sie verändert eine alte. Wir
unifizieren $t_0 = f(X, 1)$ und $t_1 = f([Y|R], Y)$:
#align(center)[
  #table(
    columns: (auto, auto, auto, auto, auto),
    table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
    [$0$], [$emptyset$], [$f(X, 1)$], [$f([Y|R], Y)$], [${X, [Y|R]}$],
    [$1$], [${X |-> [Y|R]}$], [$f([Y|R], 1)$], [$f([Y|R], Y)$], [${1, Y}$],
    [$2$], [${X |-> [1|R], Y |-> 1}$], [$f([1|R], 1)$], [$f([1|R], 1)$], [$emptyset$],
  )
]
Wer $Y |-> 1$ nur dazuschreibt, erhält ${X |-> [Y|R], Y |-> 1}$, und das ist kein
Unifikator. Richtig ist die Komposition
$ {Y |-> 1} compose {X |-> [Y|R]} = {X |-> [1|R], Y |-> 1}. $
Das ist der erste Schritt im Rezept aus #xref("komposition"): die neue Substitution auf die
alten rechten Seiten anwenden.

*Woran du denken kannst:* Nachdem du eine Variable gebunden hast, geh alle bisherigen rechten
Seiten durch und ersetze sie dort.

= Eine schnelle Probe

Beide Fehler erkennst du am Ergebnis. Ein Unifikator $sigma$, den der Algorithmus berechnet,
erfüllt
$ forall v |-> t in sigma : "Vars"(t) inter D(sigma) = emptyset, $
oder gleichwertig $sigma compose sigma = sigma$. Auf den rechten Seiten kommt also keine
Variable vor, die $sigma$ selbst bindet. In ${X |-> 1, Y |-> [X|R]}$ steht $X$ links und
rechts, da stimmt etwas nicht.

Die Probe findet nur diese beiden Fehler. Ob $sigma$ wirklich ein Unifikator ist, siehst du,
wenn du $sigma$ auf beide Ausgangsterme anwendest und die Ergebnisse vergleichst.

#quiz(
  [Welche dieser Substitutionen kann *nicht* das Ergebnis des Algorithmus sein?],
  choice[${X |-> f(Z), Y |-> Z}$][$Z$ kommt zwar zweimal rechts vor, wird aber selbst nicht gebunden. Das ist erlaubt.],
  choice(correct: true)[${X |-> f(Y), Y |-> a}$][Genau: $Y$ ist gebunden und kommt trotzdem noch rechts vor. Richtig wäre ${X |-> f(a), Y |-> a}$.],
  choice[${X |-> a, Y |-> a}$][Zwei Variablen dürfen an denselben Term gebunden sein.],
)

= Seltenere Fehler

- *Gleichheitszeichen zwischen verschiedenen Substitutionen.* Als Zwischenschritt wird manchmal
  $ { Y |-> [X|R], X |-> 1 } = { Y |-> [1|R], X |-> 1 } $
  aufgeschrieben. Hier besteht keine Gleichheit: Die linke Substitution bildet $Y$ auf $[X|R]$
  ab, die rechte auf $[1|R]$. Das sind verschiedene Terme, auch wenn beide Substitutionen $X$
  auf $1$ abbilden.
- *Zuordnungen weglassen.* Der Unifikator enthält alle Zuordnungen, die nötig sind, um die
  beiden Terme gleich zu machen. Lass keine weg, weil dich ihre Variable am Ende nicht interessiert.

In #xref("find-mgus") findest du Beispiele zum Üben.

// TODO aus dem alten Dokument:
// Der Fall "${Z |-> Y} compose {Y |-> X} = {Z |-> Y, Y |-> X}$" kann im
// Unifikationsalgorithmus nicht eintreten. Praktisch ergibt sich daraus: Wenn zwei
// Terme unifizierbar sind, dann können wir eine Substitution gemäß des Algorithmus
// auf den Ausgangstermen definieren, und die Komposition mit sich selbst bis zu einem
// Fixpunkt berechnen.

#practice("find-mgus", "check-unifier", "substitution-idempotent", "unification-course")
