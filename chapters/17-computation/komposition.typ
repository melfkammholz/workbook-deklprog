Beim Unifizieren finden wir die Werte der Variablen nicht auf einmal, sondern
nacheinander. Jeder Schritt liefert eine kleine Substitution, und am Ende wollen
wir alle zu einer einzigen zusammensetzen. Das leistet die Komposition.

= Definition

Die _Komposition_ $phi compose sigma$ ist die Hintereinanderausführung, wie bei
Funktionen und wie `(.)` in Haskell:
$ (phi compose sigma)(t) = phi(sigma(t)) quad "für alle Terme" t. $
Wir lesen sie von rechts nach links: *erst $sigma$, dann $phi$*.

= Komposition ausrechnen

Wie sieht $phi compose sigma$ als Menge aus? Wir überlegen uns, was mit einer
Variablen $v$ passiert:

- Verändert $sigma$ die Variable, steht also $v |-> t$ in $sigma$, dann wird aus
  $v$ zuerst $t$ und danach $phi(t)$.
- Verändert $sigma$ die Variable nicht, dann kommt $v$ unverändert bei $phi$ an,
  und es zählt, was $phi$ mit $v$ macht.

Daraus ergibt sich ein Rezept:

+ Übernimm jede Zuordnung $v |-> t$ aus $sigma$ und wende $phi$ auf die *rechte
  Seite* an: $v |-> phi(t)$.
+ Streiche Zuordnungen der Form $v |-> v$, falls welche entstanden sind.
+ Ergänze die Zuordnungen aus $phi$, deren Variable $sigma$ *nicht* schon
  verändert.

Als Formel:
$
phi compose sigma
  = {v |-> phi(t) | v |-> t in sigma, phi(t) != v}
  union {v |-> t | v |-> t in phi, v in.not D(sigma)}.
$

Als Beispiel berechnen wir $phi compose sigma$ für $sigma = {X |-> f(Y), Z |-> Y}$
und $phi = {Y |-> 1, X |-> 2}$:

#steps(
  step(label: "Rechte Seiten")[
    Wir wenden $phi$ auf $f(Y)$ und auf $Y$ an:
    $ {X |-> f(1), Z |-> 1} $
  ],
  step(label: "Streichen")[
    Keine Variable wird auf sich selbst abgebildet. Es gibt nichts zu streichen.
  ],
  step(label: "Ergänzen")[
    $Y |-> 1$ kommt dazu, denn $sigma$ verändert $Y$ nicht. $X |-> 2$ kommt
    *nicht* dazu: $sigma$ macht aus $X$ bereits $f(Y)$. Wenn $phi$ an der Reihe
    ist, gibt es dieses $X$ nicht mehr. Das Ergebnis ist
    $ phi compose sigma = {X |-> f(1), Z |-> 1, Y |-> 1}. $
  ],
  step(label: "Probe")[
    Wir prüfen mit dem Term $g(X, Y, Z)$. Nacheinander angewendet:
    $ phi(sigma(g(X, Y, Z))) = phi(g(f(Y), Y, Y)) = g(f(1), 1, 1). $
    Das Ergebnis aus dem letzten Schritt macht aus $g(X, Y, Z)$ auf einmal
    ebenfalls $g(f(1), 1, 1)$.
  ],
)

= Was die Komposition nicht ist

Die folgenden Beispiele stehen auch im Skript:

#align(center, table(
  columns: 2,
  align: left,
  table.header([Komposition], [Warum?]),
  [${Y |-> X} compose {Z |-> 1} = {Y |-> X, Z |-> 1}$],
  [In $1$ kommt kein $Y$ vor, und $Y$ ist noch frei.],
  [${Y |-> X} compose {Z |-> Y} = {Y |-> X, Z |-> X}$],
  [Aus $Z$ wird erst $Y$, dann $X$.],
  [${Z |-> Y} compose {Y |-> X} = {Y |-> X, Z |-> Y}$],
  [In $X$ kommt kein $Z$ vor, also bleibt $Y |-> X$. Aus $Z$ wird $Y$, und danach
   passiert nichts mehr.],
  [${Y |-> X} compose {Y |-> 2} = {Y |-> 2}$],
  [Aus $Y$ ist schon $2$ geworden. $Y |-> X$ kommt zu spät.],
))

Daran sehen wir zwei Dinge:

- Die Komposition ist *nicht die Vereinigung* der beiden Mengen. Nur in der ersten
  und der dritten Zeile kommt zufällig dasselbe heraus.
- Die Komposition ist *nicht kommutativ*. In der zweiten und der dritten Zeile
  stehen dieselben Substitutionen in umgekehrter Reihenfolge, und die Ergebnisse
  sind verschieden.

#quiz(
  [Was ist ${X |-> a} compose {Y |-> f(X)}$?],
  choice[${X |-> a, Y |-> f(X)}$][Das ist die Vereinigung. Auf die rechte Seite $f(X)$ muss noch ${X |-> a}$ angewendet werden.],
  choice(correct: true)[${X |-> a, Y |-> f(a)}$][Genau: Aus $Y$ wird erst $f(X)$, dann $f(a)$. Und $X |-> a$ kommt dazu, weil $X$ noch frei ist.],
  choice[${Y |-> f(a)}$][Und was passiert mit $X$? ${Y |-> f(X)}$ verändert $X$ nicht, danach macht ${X |-> a}$ daraus $a$.],
)

Genau diese Situation kommt gleich beim Unifizieren ständig vor: Eine neue
Zuordnung $X |-> a$ wird *von links* an die bisherigen komponiert und verändert
dabei deren rechte Seiten.

#practice(
  "composition-results",
  "composition-not-commutative",
  "composition-overwrite",
  "composition-not-union",
  "composition-conditions",
)
