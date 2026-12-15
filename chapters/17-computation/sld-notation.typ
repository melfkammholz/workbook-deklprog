In den nächsten Aufgaben schreibst du SLD-Bäume als Text. Während du schreibst, wird dein Baum gezeichnet,
und auf Knopfdruck wird er gegen das Programm geprüft. Diese Seite erklärt die Schreibweise.

= Ein Beispiel

Den Baum zu `?- double(s(s(o)), Y).` aus #xref("sld-loesungen") schreiben wir so:

```sld
?- double(s(s(o)), Y).
  | double(s(N1), s(s(M1))) :- double(N1, M1).
  | {N1 |-> s(o), Y |-> s(s(M1))}
  ?- double(s(o), M1).
    | double(s(N2), s(s(M2))) :- double(N2, M2).
    | {N2 |-> o, M1 |-> s(s(M2))}
    ?- double(o, M2).
      | double(o, o).
      | {M2 |-> o}
      ?- .                      {Y |-> s(s(s(s(o))))}
```

Es gibt nur zwei Arten von Zeilen: Knoten beginnen mit `?-`, und alles, was an einer Kante steht, beginnt
mit `|`.

= Die Bausteine

#align(center, table(
  columns: 2,
  align: left,
  table.header([Schreibweise], [Bedeutung]),
  [```sld ?- double(s(o), M1).```], [Ein Knoten mit seiner Anfrage. Der Punkt am Ende gehört dazu.],
  [```sld | double(o, o).```], [Die umbenannte Klausel, mit der der Schritt gemacht wird, vollständig mit Kopf und Rumpf.],
  [```sld | {M2 |-> o}```], [Der Unifikator dieses Schritts, in der Zeile unter der Klausel. Gibt es nichts zu binden, schreibst du `{}`.],
  [```sld ?- .   {Y |-> o}```], [Die leere Anfrage und dahinter die Lösung: komponiert und auf die Variablen der Anfrage eingeschränkt.],
  [```sld | no rule```], [Fehlschlag: Keine Klausel passt zum ersten Literal.],
  [```sld | builtin```], [Ein eingebautes Prädikat wie `is` oder `<` wurde ausgewertet, es gibt also keine Klausel. Darunter steht wie sonst der Unifikator, wenn etwas gebunden wird.],
  [```sld | builtin fails```], [Fehlschlag: Ein eingebauter Test wie `2 < 1` ist falsch.],
  [```sld % ...```], [Ein Kommentar bis zum Ende der Zeile.],
))

= Die Einrückung

Welcher Knoten unter welchem hängt, sagt allein die Einrückung:

- Die Schritte eines Knotens sind *weiter eingerückt* als der Knoten.
- Das Kind steht in *derselben Spalte* wie der Schritt, der zu ihm führt.
- Hat ein Knoten mehrere Kinder, dann stehen ihre Schritte *untereinander in derselben Spalte*, in der
  Reihenfolge der Klauseln im Programm.

Rücke mit Leerzeichen ein, nicht mit Tabulatoren. Am Programm `q(a).`, `q(b).`, `r(b).` mit der Anfrage
`?- q(X), r(X).` siehst du einen Knoten mit zwei Kindern:

```sld
?- q(X), r(X).
  | q(a).
  | {X |-> a}
  ?- r(a).
    | no rule
  | q(b).
  | {X |-> b}
  ?- r(b).
    | r(b).
    | {}
    ?- .                      {X |-> b}
```

= Was geprüft wird

- *Umbenennung:* Keine Variable der Klausel darf weiter oben auf dem Ast schon vorkommen. Auch `_` bekommt einen
  Namen, zum Beispiel `_1`, damit der Unifikator sie binden kann. Fakten ohne Variablen schreibst du
  unverändert ab.
- *Unifikator:* Es muss ein allgemeinster Unifikator des ersten Literals und des Kopfes sein. In welcher Richtung du
  zwei Variablen aneinander bindest, ist egal: `{Y |-> X1}` und `{X1 |-> Y}` sind beide richtig. Die
  Anfrage darunter muss dann dazu passen.
- *Kinder:* Alle passenden Klauseln müssen vorkommen, auch die, die in eine Sackgasse führen. Klauseln, deren Kopf nicht
  passt, schreibst du nicht auf.
- *Lösungen:* Sie müssen die Komposition der Unifikatoren auf dem Ast sein.

Für den Cut kommen zwei Zeilen dazu, die in #xref("sld-tree-cut") erklärt sind. Die vollständige
Schreibweise steht in der
#link("https://github.com/melfkammholz/sldcheck/blob/main/NOTATION.md")[Dokumentation von sldcheck]
(auf Englisch), dem Programm, das deinen Baum prüft.

#practice("sld-tree-simple", "sld-nth", "sld-tree-recursive", "sld-tree-member")
