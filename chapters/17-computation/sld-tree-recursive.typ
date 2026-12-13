Gegeben sei das Programm `append.pl`:
```prolog
app([],    L, L).
app([E|R], L, [E|RL]) :- app(R, L, RL).
```
Zeichne den SLD-Baum für die Anfrage `?- app(X, Y, [1]).` Benenne die Variablen der
Klauseln in jedem Schritt um, und schreibe an jedes Blatt die Lösung oder den Grund für den
Fehlschlag. Welche Lösungen berechnet Prolog, und an welcher Stelle schlägt eine
Unifikation fehl?

Die Notation ist dieselbe wie in #xref("sld-tree-simple").

#hint[Benenne die Variablen einer Klausel bei jeder Verwendung neu, zum Beispiel `L1` im ersten Schritt und `E2`, `R2`, `L2`, `RL2` im zweiten. Kein Name darf auf dem Ast schon vorkommen.]
#hint[Eine Klausel, deren Kopf nicht mit dem gewählten Literal unifiziert, ist keine Kante im Baum und wird nicht gezeichnet.]

#sample[
  Prolog berechnet die Lösungen $sigma_1 = {X |-> [], Y |-> [1]}$ und
  $sigma_2 = {X |-> [1], Y |-> []}$. Für $sigma_2$ ergibt sich aus der Komposition, dass
  $X |-> [1|R_2]$ mit $R_2 |-> []$ zu $X |-> [1]$ wird.

  Im Knoten `?- app(R2, L2, []).` schlägt die Unifikation mit der zweiten Klausel fehl:
  `[]` und `[E3|RL3]` sind nicht unifizierbar. Deshalb hat dieser Knoten nur ein Kind.
]
