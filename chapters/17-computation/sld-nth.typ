Betrachte die folgende Definition des Prädikats `nth(N, L, E)`, das genau dann erfüllt ist, wenn das
Element `E` an der Indexposition `N` der Liste `L` steht. Die Indizierung wird mittels Peano-Zahlen
vorgenommen und beginnt bei `o`.
```prolog
nth(o   , [E|_L], E).
nth(s(N), [_A|L], E) :- nth(N, L, E).
```
Beweise die folgende Anfrage mittels SLD-Resolution und gib den SLD-Baum sowie alle Zwischensubstitutionen
und Lösungen an.
```prolog
?- nth(X, [1, 2, 1], 1).
```

Wie du den Baum aufschreibst, steht in #xref("sld-notation").

#hint[Schreibe die Listen so um, dass erstes Element und Restliste sichtbar sind: `[1, 2, 1]` ist `[1|[2, 1]]`, und `[1]` ist `[1|[]]`.]
#hint[Im Kopf der ersten Klausel kommt `E` zweimal vor. Sie passt nur, wenn das erste Element der Liste gleich dem dritten Argument ist.]
#hint[Die Suche ist nach der letzten Lösung noch nicht zu Ende: Auch die zweite Klausel passt dort noch einmal.]

#sample[
  Prolog berechnet die Lösungen $sigma_1 = {X |-> o}$ und $sigma_2 = {X |-> s(s(o))}$: Die `1` steht an
  den Positionen 0 und 2. Für $sigma_2$ ergibt sich aus der Komposition, dass $X |-> s(N_2)$ mit
  $N_2 |-> s(N_3)$ und $N_3 |-> o$ zu $X |-> s(s(o))$ wird.

  Im Knoten `?- nth(N2, [2, 1], 1).` passt die erste Klausel nicht, weil `2` und `1` verschieden sind. Der letzte
  Ast endet bei `?- nth(N5, [], 1).`: Zur leeren Liste passt keine Klausel.
]
