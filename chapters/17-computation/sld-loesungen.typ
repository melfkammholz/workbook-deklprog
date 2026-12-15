#import "@preview/cetz:0.5.3"

Auf dem Weg von der Wurzel zu einer leeren Anfrage sammeln sich Unifikatoren an. Jeder davon verrät nur ein
kleines Stück, und viele Variablen kommen aus umbenannten Klauseln, nach denen niemand gefragt hat. Wie wird
daraus die Lösung?

= Komponieren und einschränken

Sei $A$ die ursprüngliche Anfrage und seien $phi_1, ..., phi_l$ die Unifikatoren auf dem Weg von $A$ nach
`?- .`, von oben nach unten. Die Lösung berechnen wir in zwei Schritten:

+ *Komponieren.* Zuerst wurde $phi_1$ angewendet, zuletzt $phi_l$. In der Komposition steht $phi_1$ also
  ganz *rechts*: $phi_l compose ... compose phi_1$.
+ *Einschränken.* Wir behalten nur die Zuordnungen für Variablen, die in der Anfrage vorkommen. Alle
  anderen streichen wir.

Als Formel:
$ sigma = (phi_l compose ... compose phi_1) |_("Vars"(A)). $

Als Beispiel nehmen wir ein Prädikat, das Peano-Zahlen verdoppelt:

#let program = ```prolog
double(o, o).                          % (1)
double(s(N), s(s(M))) :- double(N, M). % (2)
```
#program

Der SLD-Baum zu `?- double(s(s(o)), Y).` besteht aus einem einzigen Ast, denn zu jedem Literal passt nur eine
Klausel:

#sld-tree(program: program, ```sld
?- double(s(s(o)), Y).
  | double(s(N1), s(s(M1))) :- double(N1, M1).
  | {N1 |-> s(o), Y |-> s(s(M1))}
  ?- double(s(o), M1).
    | double(s(N2), s(s(M2))) :- double(N2, M2).
    | {N2 |-> o, M1 |-> s(s(M2))}
    ?- double(o, M2).
      | double(o, o).
      | {M2 |-> o}
      ?- .
```)

Die Unifikatoren heißen von oben nach unten $phi_1$, $phi_2$ und $phi_3$:
$ phi_1 &= {N_1 |-> s(o), Y |-> s(s(M_1))} \
  phi_2 &= {N_2 |-> o, M_1 |-> s(s(M_2))} \
  phi_3 &= {M_2 |-> o} $

#steps(
  step(label: "Start")[
    Wir beginnen mit dem obersten Unifikator:
    $ phi_1 = {N_1 |-> s(o), Y |-> s(s(M_1))}. $
    Von $Y$ wissen wir bisher nur, dass es mit zwei $s$ beginnt.
  ],
  step(label: "Den zweiten dazu")[
    Wir wenden $phi_2$ auf die rechten Seiten an und ergänzen dann die Zuordnungen aus $phi_2$:
    $ phi_2 compose phi_1 = {N_1 |-> s(o), Y |-> s(s(s(s(M_2)))), N_2 |-> o, M_1 |-> s(s(M_2))}. $
  ],
  step(label: "Den dritten dazu")[
    Genauso mit $phi_3$:
    $ phi_3 compose phi_2 compose phi_1 = {&N_1 |-> s(o), Y |-> s(s(s(s(o)))), \ &N_2 |-> o, M_1 |-> s(s(o)), M_2 |-> o}. $
  ],
  step(label: "Einschränken")[
    In der Anfrage `?- double(s(s(o)), Y).` kommt nur die Variable $Y$ vor. Übrig bleibt die Lösung
    $ sigma = {Y |-> s(s(s(s(o))))}. $
  ],
  step(label: "Probe")[
    Wir setzen die Lösung in die Anfrage ein: `double(s(s(o)), s(s(s(s(o)))))`. Das Doppelte von 2 ist 4, das
    passt.
  ],
)

= Schneller: den Pfeilen folgen

Im Beispiel haben wir auch $N_1$, $N_2$ und $M_1$ ausgerechnet und am Ende wieder gestrichen. Bei einem
langen Ast ist das viel Schreibarbeit. Oft kannst du die Lösung direkt ablesen, indem du nur die Variablen der
Anfrage verfolgst. Ein Graph hilft dabei:

- Die *Knoten* sind Terme.
- Für jede Zuordnung $X |-> t$ aus einem der Unifikatoren zeichnen wir eine Kante von $X$ nach $t$.
- Von $t$ zeichnen wir eine Kante zu jeder Variablen, die in $t$ vorkommt.

Für $phi_1$, $phi_2$ und $phi_3$ sieht er so aus:

#align(center, diagram(cetz.canvas({
  import cetz.draw: *
  set-style(mark: (end: ">", scale: 0.8, fill: black))
  let node(name, x, y, body) = content((x, y), body, padding: 0.14, name: name)
  let bind(a, b) = line(a, b)
  let within(a, b) = line(a, b, stroke: (dash: "dashed"))

  node("Y", 0, 0, $Y$)
  node("t1", 2, 0, $s(s(M_1))$)
  node("M1", 4, 0, $M_1$)
  node("t2", 6, 0, $s(s(M_2))$)
  node("M2", 8, 0, $M_2$)
  node("o", 9.6, 0, $o$)
  node("N2", 8, -1.2, $N_2$)
  node("N1", 0, -1.2, $N_1$)
  node("t3", 2, -1.2, $s(o)$)
  bind("Y", "t1")
  within("t1", "M1")
  bind("M1", "t2")
  within("t2", "M2")
  bind("M2", "o")
  bind("N2", "o")
  bind("N1", "t3")
})))

Die durchgezogenen Pfeile sind Zuordnungen, die gestrichelten führen zu den Variablen eines Terms. Uns
interessiert nur, was wir von $Y$ aus erreichen. Wir gehen bis zum Ende des Wegs und setzen dann rückwärts
ein:

#steps(
  step(label: "Vorwärts")[
    Von $Y$ aus kommen wir über $M_1$ und $M_2$ bis zu $o$. Dort geht es nicht weiter. $N_1$ und
    $N_2$ erreichen wir nicht, sie spielen für die Lösung keine Rolle.
  ],
  step(label: "Rückwärts")[
    - $M_2$ ist $o$.
    - $M_1$ ist $s(s(M_2))$, also $s(s(o))$.
    - $Y$ ist $s(s(M_1))$, also $s(s(s(s(o))))$.
  ],
)

Das ist dieselbe Lösung wie oben. Enthält ein Term mehrere Variablen, dann führen mehrere gestrichelte Pfeile
von ihm weg, und wir folgen allen. Endet ein Weg bei einer Variablen ohne ausgehenden Pfeil, dann bleibt
diese Variable in der Lösung stehen.

Das Verfahren klappt, weil auf einem Ast jede Variable höchstens einmal gebunden wird: Nach einem Schritt
kommt sie in der Anfrage nicht mehr vor, und durch das Umbenennen taucht sie auch nicht wieder auf. Bei
beliebigen Substitutionen ist das anders. Warum es dann schiefgehen kann, untersuchst du in
#xref("upto-graph").

Den Graphen musst du in einer Aufgabe nicht zeichnen, wenn nur die Lösung gefragt ist. Er ist ein
Hilfsmittel, und mit etwas Übung folgst du den Pfeilen im Kopf.

#quiz(
  [Auf dem Weg zu `?- .` stehen $phi_1 = {X |-> [1|R_1]}$, $phi_2 = {R_1 |-> [2|R_2]}$ und
   $phi_3 = {R_2 |-> []}$. Die Anfrage enthält nur $X$. Was ist die Lösung?],
  choice[${X |-> [1|R_1]}$][$R_1$ wird später noch gebunden. Folge dem Weg von $R_1$ aus weiter.],
  choice(correct: true)[${X |-> [1, 2]}$][Genau: $R_2$ ist $[]$, also ist $R_1$ die Liste $[2]$ und $X$ die Liste $[1, 2]$.],
  choice[${X |-> [1, 2], R_1 |-> [2], R_2 |-> []}$][Das ist die Komposition. Es fehlt noch die Einschränkung auf die Variablen der Anfrage.],
)

#quiz(
  [Die Anfrage enthält keine Variablen, und wir finden einen Weg zu `?- .`. Was ist die Lösung?],
  choice[Es gibt keine, also antwortet Prolog mit `false`.][`false` bedeutet, dass es keinen Beweis gibt. Hier haben wir aber einen gefunden.],
  choice(correct: true)[$emptyset$][Genau: Nach der Einschränkung bleibt keine Zuordnung übrig. Prolog antwortet mit `true`.],
  choice[Die Komposition aller Unifikatoren.][Die Variablen darin kommen alle aus umbenannten Klauseln und werden durch die Einschränkung gestrichen.],
)

#practice("upto-graph", "append-unifier")
