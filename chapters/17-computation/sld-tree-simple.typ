Gegeben sei das Programm `simple.pl`:
```prolog
p(a).
p(b).
q(b).
r(X) :- p(X), q(X).
```
Zeichne den SLD-Baum für die Anfrage `?- r(Y).` Schreibe an jeden Schritt die umbenannte
Klausel und den Unifikator, und an jedes Blatt die Lösung oder den Grund für den Fehlschlag.
Welche Lösungen berechnet Prolog? Dein Baum wird gegen das Programm geprüft, und du siehst
jeden Fehler, der darin steckt.

Den Baum schreibst du als Text. Die Schreibweise wird in #xref("sld-notation") erklärt.

#hint[Die Kinder eines Knotens stehen in der Reihenfolge, in der Prolog die Klauseln ausprobiert: in der Reihenfolge des Programms.]
#hint[Fakten ohne Variablen wie `q(b).` musst du nicht umbenennen. Ist nichts zu binden, ist der Unifikator `{}`.]
#hint[Die Lösung an einem Erfolgsblatt ist die Komposition der Unifikatoren auf dem Ast, eingeschränkt auf die Variablen der Anfrage.]
