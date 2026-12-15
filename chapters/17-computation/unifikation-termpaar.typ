Überprüfe mithilfe des Algorithmus zur Bestimmung eines allgemeinsten Unifikators das
folgende Termpaar auf Unifizierbarkeit:
- $t_0 = f(a, g(X, f(Z)), h(Z))$
- $t_1 = f(Y, g(Y, f(b)), h(Y))$

Gib einen allgemeinsten Unifikator an, falls die Terme unifiziert werden können. Weshalb ist
andernfalls die Unifikation fehlgeschlagen?

#hint[
  Lege eine Tabelle wie in #xref("unifikationsalgorithmus") an, mit einer Zeile pro Runde und den
  Spalten $k$, $sigma_k$, $sigma_k (t_0)$, $sigma_k (t_1)$ und Unstimmigkeitsmenge.
]
#hint[
  Wenn du eine Variable bindest, ersetze sie in *beiden* Termen und an *allen* Stellen, bevor du
  weiter vergleichst.
]

#sample[
  #align(center, table(
    columns: 5,
    align: left,
    table.header([$k$], [$sigma_k$], [$sigma_k (t_0)$], [$sigma_k (t_1)$], [$"ds"$]),
    [$0$], [$emptyset$], [$f(a, g(X, f(Z)), h(Z))$], [$f(Y, g(Y, f(b)), h(Y))$], [${a, Y}$],
    [$1$], [${Y |-> a}$], [$f(a, g(X, f(Z)), h(Z))$], [$f(a, g(a, f(b)), h(a))$], [${X, a}$],
    [$2$], [${Y |-> a, X |-> a}$], [$f(a, g(a, f(Z)), h(Z))$], [$f(a, g(a, f(b)), h(a))$], [${Z, b}$],
    [$3$], [${Y |-> a, X |-> a, Z |-> b}$], [$f(a, g(a, f(b)), h(b))$], [$f(a, g(a, f(b)), h(a))$], [${b, a}$],
  ))

  Die letzte Unstimmigkeitsmenge ${b, a}$ enthält keine Variable, sondern zwei verschiedene
  Konstanten. Der Algorithmus gibt "fail" aus, die Terme sind nicht unifizierbar.

  Der Grund: Das erste Argument erzwingt $Y |-> a$, das zweite $Z |-> b$. Im dritten Argument
  treffen aber $h(Z)$ und $h(Y)$ aufeinander, $Z$ und $Y$ müssten also gleich sein.
]
