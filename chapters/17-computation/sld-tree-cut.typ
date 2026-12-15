Gegeben sei das Programm `cut.pl`:
```prolog
q(1).
q(2).
r(2).
p(X) :- q(X), !, r(X).
p(3).
```
Zeichne den SLD-Baum für die Anfrage `?- p(Y).` und markiere, welche Teile durch den Cut
abgeschnitten werden. Welche Lösungen berechnet Prolog? Wie verändert sich das Ergebnis,
wenn wir den Cut entfernen?

*Der Cut.* Ist das aktuelle Literal ein Cut, dann betrachten wir im nächsten Schritt die
Anfrage ohne den Cut. Das Beweisen des Cuts führt dazu, dass sowohl für die Regel, die
den Cut eingeführt hat, als auch für alle Literale, die in dieser Regel links vom Cut
stehen, keine alternativen Resolutionsschritte mehr durchgeführt werden.

Die Schreibweise wird in #xref("sld-notation") erklärt. Für den Cut kommt hinzu:
- Gib dem Knoten, in dem der Cut gewählt wird, hinter dem Ziel einen Namen, zum Beispiel
  `?- !, r(1).   @c`. Sein einziger Schritt ist `| !`.
- Jede Alternative, die der Cut abschneidet, zeichnest du nicht, sondern schreibst an ihre
  Stelle `| pruned q/1 #2 by @c`: Die zweite Klausel von `q/1` wird wegen des Cuts in `@c`
  nicht ausprobiert.

#hint[Der Cut schneidet die Alternativen des Knotens ab, der die Klausel mit dem Cut aufgerufen hat, und die aller Knoten zwischen diesem und dem Cut.]
#hint[Ein `pruned`-Eintrag steht dort, wo der abgeschnittene Ast stehen würde, also nach den Ästen der Klauseln, die vor ihm kommen.]
#hint[Nur Alternativen, deren Kopf unifizieren würde, werden als `pruned` aufgeführt.]

#sample[
  Prolog berechnet keine Lösung, die Antwort ist `false`. Ohne den Cut gibt es die
  Lösungen ${Y |-> 2}$ und ${Y |-> 3}$.
]
