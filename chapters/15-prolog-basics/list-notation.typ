In Haskell sind `[1, 2, 3]`, `1 : [2, 3]` und `1 : 2 : 3 : []` drei
Schreibweisen für dieselbe Liste. Auch in Prolog können wir eine Liste
verschieden aufschreiben. Dem Muster `x : xs` entspricht hier `[X|Xs]`: Vor dem
`|` steht das erste Element, dahinter die _Restliste_. Vor dem `|` dürfen auch
mehrere Elemente stehen, etwa `[X, Y|Zs]` für `x : y : zs`.

Mit `=` fragen wir Prolog, ob zwei Terme _unifizierbar_ sind: Gibt es Werte für
die Variablen, sodass auf beiden Seiten dasselbe steht?

Entscheide für jede Anfrage, ob die beiden Listen unifizierbar sind. Wenn ja, gib
an, welche Werte die Variablen bekommen. Wenn nein, begründe, woran es scheitert.

+ `?- [1, 2, 3] = [1|[2, 3]].`
+ `?- [1, 2|[3]] = [1|[2|[3|[]]]].`
+ `?- [1, 2, 3] = [1, 2|3].`
+ `?- [1|[2]] = [1, [2]].`
+ `?- [X|Xs] = [1].`
+ `?- [X|Xs] = [].`
+ `?- [X, Y] = [1|Ys].`
+ `?- [X, Y|Zs] = [1].`
+ `?- [X|Xs] = [[1, 2], 3].`
+ `?- [X, X] = [1|[2]].`

Überlege dir zuerst eine Antwort und probiere die Anfragen danach in Prolog aus.

#hint[
  Schreibe beide Seiten in die ausführliche Schreibweise um, in der vor jedem `|`
  genau ein Element steht. Aus `[1, 2]` wird so `[1|[2|[]]]`. Vergleiche dann
  Element für Element.
]
#hint[
  Hinter dem `|` steht immer die ganze Restliste, nicht das nächste Element.
]

#sample[
  Ohne Variablen müssen beide Seiten dieselbe Liste sein:

  1. Ja. Beides ist `[1|[2|[3|[]]]]`.
  2. Ja. Auch das sind nur zwei Schreibweisen für `[1, 2, 3]`.
  3. Nein. Links bleibt nach `1` und `2` die Restliste `[3]`, rechts die Zahl `3`.
     `[1, 2|3]` ist zwar ein gültiger Term, aber keine richtige Liste, denn sie
     endet nicht mit `[]`. In Haskell wäre `1 : 2 : 3` ein Typfehler.
  4. Nein. Links steht `[1, 2]`, rechts eine Liste, deren zweites Element selbst
     eine Liste ist. Die Zahl `2` und die Liste `[2]` sind verschieden.
]

#sample[
  Mit Variablen suchen wir passende Werte:

  5. Ja, mit `X = 1` und `Xs = []`, denn `[1]` ist `[1|[]]`.
  6. Nein. `[X|Xs]` hat mindestens ein Element, `[]` hat keines.
  7. Ja, mit `X = 1` und `Ys = [Y]`. `Y` bleibt dabei frei: Die Restliste hat genau
     ein Element, aber wir wissen nicht, welches.
  8. Nein. `[X, Y|Zs]` hat mindestens zwei Elemente, `[1]` nur eines.
  9. Ja, mit `X = [1, 2]` und `Xs = [3]`. Das erste Element ist selbst eine Liste,
     und die Restliste ist `[3]`, nicht `3`.
  10. Nein. Rechts steht `[1, 2]`. `X` müsste zugleich `1` und `2` sein.
]
