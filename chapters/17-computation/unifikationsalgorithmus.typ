Jetzt setzen wir alles zusammen: Die Unstimmigkeitsmenge zeigt uns die nächste
Stelle, an der sich die Terme unterscheiden, und die Komposition fügt die neue Zuordnung zu den
bisherigen hinzu. Das wiederholen wir, bis die Terme gleich sind oder klar ist, dass
es nicht geht.

= Der Algorithmus

*Eingabe:* Terme $t_0$ und $t_1$. \
*Ausgabe:* ein allgemeinster Unifikator von $t_0$ und $t_1$, falls sie unifizierbar sind,
sonst "fail".

+ Setze $k := 0$ und $sigma_0 := emptyset$.
+ Berechne $"ds"(sigma_k (t_0), sigma_k (t_1))$. Ist die Menge leer, dann gib
  $sigma_k$ aus.
+ Ist die Menge von der Form ${x, t}$, wobei $x$ eine Variable ist, die *nicht in
  $t$ vorkommt*, dann setze
  $ sigma_(k+1) := {x |-> t} compose sigma_k, $
  erhöhe $k$ um $1$ und gehe zu Schritt 2. \
  Andernfalls gib "fail" aus.

In jeder Runde passiert also dreierlei: die aktuelle Substitution auf *beide*
Ausgangsterme anwenden, die erste Unstimmigkeit suchen, die neue Zuordnung *von links*
komponieren.

= Ein Beispiel Schritt für Schritt

Wir unifizieren $t_0 = p(X, f(Y), Y)$ und $t_1 = p(g(Z), f(a), Z)$.

#steps(
  step(label: "Start")[
    Wir beginnen mit $sigma_0 = emptyset$, also mit den Ausgangstermen:
    $ p(X, f(Y), Y) quad "und" quad p(g(Z), f(a), Z). $
    Die erste Unstimmigkeit ist ${X, g(Z)}$. $X$ kommt in $g(Z)$ nicht vor, also
    $ sigma_1 = {X |-> g(Z)} compose emptyset = {X |-> g(Z)}. $
  ],
  step(label: "Runde 1")[
    Wir wenden $sigma_1$ auf die Ausgangsterme an:
    $ p(g(Z), f(Y), Y) quad "und" quad p(g(Z), f(a), Z). $
    Das erste Argument stimmt jetzt überein. Die nächste Unstimmigkeit ist ${Y, a}$:
    $ sigma_2 = {Y |-> a} compose {X |-> g(Z)} = {X |-> g(Z), Y |-> a}. $
    In $g(Z)$ kommt kein $Y$ vor, die alte Zuordnung bleibt also, wie sie ist.
  ],
  step(label: "Runde 2")[
    Wir wenden $sigma_2$ an. Dabei wird auch das $Y$ im *dritten* Argument ersetzt:
    $ p(g(Z), f(a), a) quad "und" quad p(g(Z), f(a), Z). $
    Die Unstimmigkeit ist ${a, Z}$. Die Variable steht diesmal rechts, das macht keinen
    Unterschied:
    $ sigma_3 = {Z |-> a} compose {X |-> g(Z), Y |-> a} = {X |-> g(a), Y |-> a, Z |-> a}. $
    Hier ändert sich eine *alte* Zuordnung: Aus $X |-> g(Z)$ wird $X |-> g(a)$.
  ],
  step(label: "Runde 3")[
    Wir wenden $sigma_3$ an:
    $ p(g(a), f(a), a) quad "und" quad p(g(a), f(a), a). $
    Die Terme sind gleich, die Unstimmigkeitsmenge ist leer. $sigma_3$ ist ein
    allgemeinster Unifikator.
  ],
)

Am übersichtlichsten ist eine Tabelle mit einer Zeile pro Runde. So kannst du auch in den
Aufgaben vorgehen:

#align(center, table(
  columns: 5,
  align: left,
  table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
  [$0$], [$emptyset$], [$p(X, f(Y), Y)$], [$p(g(Z), f(a), Z)$], [${X, g(Z)}$],
  [$1$], [${X |-> g(Z)}$], [$p(g(Z), f(Y), Y)$], [$p(g(Z), f(a), Z)$], [${Y, a}$],
  [$2$], [${X |-> g(Z), Y |-> a}$], [$p(g(Z), f(a), a)$], [$p(g(Z), f(a), Z)$], [${a, Z}$],
  [$3$], [${X |-> g(a), Y |-> a, Z |-> a}$], [$p(g(a), f(a), a)$], [$p(g(a), f(a), a)$], [$emptyset$],
))

Schreibe die beiden mittleren Spalten wirklich auf. Wer sie weglässt und nur die
Ausgangsterme ansieht, übersieht leicht, dass sich Variablen inzwischen geändert haben. Das ist
einer der häufigsten Fehler, siehe #xref("unification-mistakes").

= Wann schlägt die Unifikation fehl?

Schritt 3 endet in zwei Fällen mit "fail".

*Keine Variable.* In der Unstimmigkeitsmenge stehen zwei Terme mit verschiedenen Funktoren,
verschiedenen Konstanten oder verschieden vielen Argumenten. Das kann auch erst nach
ein paar Runden passieren. Ein Beispiel aus dem Skript sind $"equ"(f(1), g(X))$ und $"equ"(Y, Y)$:

#align(center, table(
  columns: 5,
  align: left,
  table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
  [$0$], [$emptyset$], [$"equ"(f(1), g(X))$], [$"equ"(Y, Y)$], [${f(1), Y}$],
  [$1$], [${Y |-> f(1)}$], [$"equ"(f(1), g(X))$], [$"equ"(f(1), f(1))$], [${g(X), f(1)}$],
))

$g$ und $f$ sind verschiedene Funktoren, also "fail".

*Die Variable kommt im Term vor.* Für $f(X, X)$ und $f(Y, g(Y))$ erhalten wir:

#align(center, table(
  columns: 5,
  align: left,
  table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
  [$0$], [$emptyset$], [$f(X, X)$], [$f(Y, g(Y))$], [${X, Y}$],
  [$1$], [${X |-> Y}$], [$f(Y, Y)$], [$f(Y, g(Y))$], [${Y, g(Y)}$],
))

$Y$ kommt in $g(Y)$ vor, also "fail". Diese Prüfung heißt _Vorkommenstest_ (englisch
_occurs check_).

= Wozu der Vorkommenstest?

Egal, was wir für $Y$ einsetzen: $g(Y)$ enthält es und hat immer ein $g$ mehr. Kein
endlicher Term ist gleich einem echten Teil von sich selbst. $Y$ und $g(Y)$ sind also nicht
unifizierbar.

Ohne den Test würden wir $Y |-> g(Y)$ binden. Danach stünde aber
$g(Y)$ neben $g(g(Y))$, die nächste Unstimmigkeit wäre wieder ${Y, g(Y)}$, und so ginge es
endlos weiter. Der Test verhindert das. In allen anderen Fällen verschwindet mit
jeder Runde eine Variable aus beiden Termen, und davon gibt es nur endlich viele.

#remark[
  Prolog-Systeme lassen den Vorkommenstest meist weg, weil er Zeit kostet und selten
  anschlägt. In SWI-Prolog gelingt `?- X = f(X).` und liefert einen zyklischen Term.
  Mit Test fragst du `?- unify_with_occurs_check(X, f(X)).` und bekommst `false`. Wenn
  *du* unifizierst, gehört der Test immer dazu.
]

= Der Satz von Robinson

Damit können wir die beiden offenen Fragen aus #xref("unifikatoren") beantworten. Der
_Unifikationssatz von Robinson_ sagt für beliebige Terme $t_0$ und $t_1$:

- Sind $t_0$ und $t_1$ unifizierbar, dann gibt der Algorithmus einen allgemeinsten
  Unifikator aus.
- Sind sie es nicht, dann gibt er "fail" aus.

Der Algorithmus terminiert also immer, und unifizierbare Terme haben immer einen
allgemeinsten Unifikator.

#quiz(
  [Der Algorithmus hat $sigma_1 = {X |-> f(Y)}$ berechnet, und die nächste
   Unstimmigkeitsmenge ist ${Y, b}$. Was ist $sigma_2$?],
  choice[${X |-> f(Y), Y |-> b}$][Die neue Zuordnung muss auch in die alten rechten Seiten eingesetzt werden. Berechne ${Y |-> b} compose {X |-> f(Y)}$.],
  choice(correct: true)[${X |-> f(b), Y |-> b}$][Genau: ${Y |-> b} compose {X |-> f(Y)}$ macht aus $f(Y)$ den Term $f(b)$.],
  choice[${Y |-> b}$][Die alte Zuordnung für $X$ geht nicht verloren.],
)

#quiz(
  [Die Unstimmigkeitsmenge ist ${g(X), X}$. Was gibt der Algorithmus aus?],
  choice[${X |-> g(X)}$][$X$ kommt in $g(X)$ vor. Danach wären die Terme immer noch verschieden.],
  choice(correct: true)["fail"][Genau: Der Vorkommenstest schlägt an.],
  choice[$emptyset$][$emptyset$ wäre nur richtig, wenn die Terme schon gleich wären.],
)

Hier füllt sich die Tabelle Schritt für Schritt. Bestimme vor jedem Klick selbst, was als Nächstes
in der Tabelle steht. Nicht alle vier Beispiele sind unifizierbar.

#unification(
  ("p(X, g(X), Y)", "p(Z, Y, g(a))"),
  ("[X, Y|Xs]", "[1, X, 3]"),
  ("q(X, Y, a)", "q(Y, b, X)"),
  ("k(X, g(Y), Y)", "k(h(Y), g(Z), h(X))"),
)

#practice(
  "find-mgus",
  "mgu-exists",
  "unification-terminates",
  "unification-failures",
  "occurs-naive",
  "occurs-check",
)
