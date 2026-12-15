Wann passt eine Klausel zu einer Anfrage? Die Anfrage `?- parent(eagle, P).` und
der Fakt `parent(eagle, bird).` sind nicht gleich, aber mit ${P |-> "bird"}$
werden sie es. Zwei Terme durch Einsetzen gleich zu machen, heißt _Unifikation_.

= Unifikatoren

Eine Substitution $sigma$ heißt _Unifikator_ der Terme $t_1$ und $t_2$, falls
$ sigma(t_1) = sigma(t_2). $
Gibt es einen Unifikator, dann heißen $t_1$ und $t_2$ _unifizierbar_. Zwei Punkte
sind dabei wichtig:

- Es ist *dieselbe* Substitution, die wir auf beide Terme anwenden. Variablen dürfen in
  beiden Termen vorkommen.
- Gleich heißt *syntaktisch* gleich: Beide Bäume müssen Knoten für Knoten
  übereinstimmen. Gerechnet wird nicht, `1 + 2` und `3` sind verschiedene Terme.

= Allgemeinste Unifikatoren

Als Beispiel nehmen wir zwei Datumsangaben, in denen jeweils etwas offen ist:
```prolog
datum(Tag, Monat, 83)
datum(3,   M,     J)
```
Beide der folgenden Substitutionen sind Unifikatoren:

#let Tag = math.italic("Tag")
#let Monat = math.italic("Monat")

#align(center, table(
  columns: 2,
  align: left,
  table.header([Unifikator], [Ergebnis für beide Terme]),
  [$sigma_1 = {Tag |-> 3, Monat |-> 4, M |-> 4, J |-> 83}$], [`datum(3, 4, 83)`],
  [$sigma_2 = {Tag |-> 3, Monat |-> M, J |-> 83}$], [`datum(3, M, 83)`],
))

Damit die Terme gleich werden, müssen $Monat$ und $M$ übereinstimmen. Dass beide
$4$ sind, verlangt niemand. $sigma_1$ legt also mehr fest als nötig, $sigma_2$ nur
das Nötigste. Aus $sigma_2$ bekommen wir $sigma_1$, indem wir $M$ nachträglich festlegen:
$ sigma_1 = {M |-> 4} compose sigma_2. $

Ein Unifikator $sigma$ heißt _allgemeinster Unifikator_ (englisch _most general
unifier_, kurz _mgu_), wenn wir jeden anderen Unifikator so aus ihm bekommen:
Für jeden Unifikator $sigma'$ gibt es eine Substitution $phi$ mit
$ sigma' = phi compose sigma. $
Hier ist $sigma_2$ ein allgemeinster Unifikator, $sigma_1$ nicht.

Prolog rechnet immer mit allgemeinsten Unifikatoren. Würde es zu früh $M |-> 4$
wählen, gingen alle Lösungen mit einem anderen Monat verloren, oder Prolog müsste alle Monate
durchprobieren.

= Nicht eindeutig

Zwei Terme können mehrere allgemeinste Unifikatoren haben. Für $f(X)$ und $f(Y)$
sind es zum Beispiel
$ sigma = {X |-> Y} quad "und" quad sigma' = {Y |-> X}. $
Beide machen die Terme gleich, und keiner legt mehr fest als der andere, denn sie
gehen auseinander hervor:
$ {X |-> Y} compose {Y |-> X} = {X |-> Y} quad "und" quad
  {Y |-> X} compose {X |-> Y} = {Y |-> X}. $
Rechne das mit dem Rezept aus #xref("komposition") nach: Dabei entsteht
jedes Mal eine Zuordnung der Form $v |-> v$, die wir streichen.

Allgemeinste Unifikatoren unterscheiden sich immer nur darin, wie die übrigen
Variablen heißen. Es genügt deshalb, _einen_ zu finden. Darum sagen wir "ein"
allgemeinster Unifikator und nicht "der".

#quiz(
  [Welche Substitution ist ein allgemeinster Unifikator von $g(X, b)$ und $g(a, Y)$?],
  choice[${X |-> a}$][Damit entstehen $g(a, b)$ und $g(a, Y)$. Das ist noch nicht gleich, also ist es gar kein Unifikator.],
  choice(correct: true)[${X |-> a, Y |-> b}$][Genau: Beide Terme werden zu $g(a, b)$, und beide Zuordnungen sind nötig.],
  choice[${X |-> a, Y |-> b, Z |-> c}$][Das ist ein Unifikator, aber er legt mit $Z |-> c$ mehr fest als nötig.],
)

#quiz(
  [Welche Substitution ist *kein* allgemeinster Unifikator von $f(X, Y)$ und $f(Y, X)$?],
  choice[${X |-> Y}$][Doch: Beide Terme werden zu $f(Y, Y)$, und mehr wird nicht festgelegt.],
  choice[${Y |-> X}$][Doch: Beide Terme werden zu $f(X, X)$, und mehr wird nicht festgelegt.],
  choice(correct: true)[${X |-> a, Y |-> a}$][Genau: Die Terme werden zwar gleich, aber $X$ und $Y$ müssen nicht $a$ sein.],
)

Offen sind jetzt zwei Fragen: Gibt es für unifizierbare Terme immer einen
allgemeinsten Unifikator, und wie finden wir ihn? Beide beantworten wir in
#xref("unifikationsalgorithmus").

#practice("literal-match", "unifiable-definition", "unifier-mgu")
