#import "/chapters/17-computation/lib/term-tree.typ": n, term-trees

Unifikation steckt nicht nur in Prolog. Auch Haskell unifiziert, und zwar jedes Mal, wenn es den Typ eines
Ausdrucks prüft oder herleitet. Mit dem Algorithmus aus #xref("unifikationsalgorithmus") kannst du das
jetzt selbst nachrechnen.

= Typen sind Terme

Einen Typ können wir als Term lesen:

- *Typvariablen* wie `a` und `b` sind die Variablen.
- *Typkonstruktoren* wie `Bool`, `Maybe` und `->` sind die Funktoren. `Bool` hat keine Argumente, `Maybe` hat
  eins, und `->` hat zwei: den Typ des Arguments und den des Ergebnisses.

Der Typ von `map` und der Typ `(Bool -> Bool) -> r` sehen als Bäume so aus:

#align(center, diagram(term-trees(
  (
    tree: n(`->`, n(`->`, n(`a`, mark: true), n(`b`)), n(`->`, n(`[]`, n(`a`)), n(`[]`, n(`b`)))),
    caption: `(a -> b) -> [a] -> [b]`,
  ),
  (
    tree: n(`->`, n(`->`, n(`Bool`, mark: true), n(`Bool`)), n(`r`)),
    caption: `(Bool -> Bool) -> r`,
  ),
)))

`->` ist rechtsassoziativ, `(a -> b) -> [a] -> [b]` bedeutet also `(a -> b) -> ([a] -> [b])`. Darum hat die
Wurzel genau zwei Kinder. Den Listentyp `[a]` lesen wir als Konstruktor `[]` mit dem Argument `a`. Die
erste Unstimmigkeit ist eingerahmt: {`a`, `Bool`}.

#remark[
  Achte auf die Schreibweise: In Haskell beginnen Typvariablen mit einem *kleinen* Buchstaben und
  Konstruktoren mit einem großen. In Prolog ist es bei Variablen und Atomen umgekehrt.
]

= Der Typ einer Anwendung

Welchen Typ hat `f x`? Die Funktion `f` muss ein Argument annehmen, das den Typ von `x` hat. Über das
Ergebnis wissen wir noch nichts, also nehmen wir dafür eine neue Variable `r`:

+ Schreibe die Typen von `f` und `x` mit *frischen* Variablen auf, sodass sie keine gemeinsam haben.
+ Unifiziere den Typ von `f` mit `(Typ von x) -> r`.
+ Gelingt das mit dem allgemeinsten Unifikator $sigma$, dann hat `f x` den Typ, auf den $sigma$ die Variable `r` abbildet. Andernfalls
  hat `f x` keinen Typ, und GHC meldet einen Fehler.

Die frischen Variablen kennst du schon: Aus demselben Grund benennen wir in der SLD-Resolution die Variablen
einer Klausel um. Das `a` im Typ von `map` hat mit einem `a` in einem anderen Typ nichts zu tun.

Weil $sigma$ ein *allgemeinster* Unifikator ist, bekommen wir auch den *allgemeinsten Typ* des
Ausdrucks.

= Ein Beispiel: `map not`

Wir kennen `map :: (a -> b) -> [a] -> [b]` und `not :: Bool -> Bool`. Also unifizieren wir

#align(center, table(
  columns: 2,
  align: left,
  [$t_0$], [`(a -> b) -> [a] -> [b]`],
  [$t_1$], [`(Bool -> Bool) -> r`],
))

In der Tabelle stehen die beiden Typen untereinander:

#align(center, table(
  columns: 3,
  align: left,
  table.header([$k$], [$sigma_k (t_0)$, darunter $sigma_k (t_1)$], [$"ds"$]),
  [$0$], [`(a -> b) -> [a] -> [b]` \ `(Bool -> Bool) -> r`], [{`a`, `Bool`}],
  [$1$], [`(Bool -> b) -> [Bool] -> [b]` \ `(Bool -> Bool) -> r`], [{`b`, `Bool`}],
  [$2$], [`(Bool -> Bool) -> [Bool] -> [Bool]` \ `(Bool -> Bool) -> r`], [{`[Bool] -> [Bool]`, `r`}],
  [$3$], [`(Bool -> Bool) -> [Bool] -> [Bool]` \ `(Bool -> Bool) -> [Bool] -> [Bool]`], [$emptyset$],
))

Der allgemeinste Unifikator ist
#align(center)[$sigma_3 =$ {`a` $|->$ `Bool`, `b` $|->$ `Bool`, `r` $|->$ `[Bool] -> [Bool]`},]
und der Typ von `map not` ist das, was für `r` herauskommt:

```haskell
map not :: [Bool] -> [Bool]
```

= Typfehler sind Fehlschläge

Der Algorithmus kann auf zwei Arten fehlschlagen. Beide kennst du auch als Fehlermeldung von GHC.

*Verschiedene Konstruktoren.* Für `not 'a'` unifizieren wir `Bool -> Bool` mit `Char -> r`. Gleich die erste
Unstimmigkeitsmenge enthält `Bool` und `Char`, also keine Variable, und der Algorithmus gibt "fail" aus. GHC nennt
dieselben beiden Typen:

```text
Couldn't match expected type ‘Bool’ with actual type ‘Char’
```

*Der Vorkommenstest.* Welchen Typ hat `\x -> x x`? Den Typ von `x` kennen wir nicht, also nennen wir ihn `t`.
Im Rumpf wird `x` auf sich selbst angewendet. Wir unifizieren deshalb den Typ der Funktion, `t`, mit
`t -> r`. Die Unstimmigkeitsmenge enthält `t` und `t -> r`. Diesmal ist eine Variable dabei, aber
sie kommt im anderen Typ vor: "fail". Auch das steht in der Meldung von GHC, nur mit anderen Namen:

```text
Couldn't match expected type ‘t1’ with actual type ‘t1 -> t2’
```

Wäre die Zuordnung erlaubt, dann müsste `t` der unendliche Typ `((... -> r) -> r) -> r` sein. Anders als
Prolog-Systeme lässt GHC den Vorkommenstest darum nicht weg.

#remark[
  Warum bekommt das zweite `x` keine frischen Variablen? Frische Variablen gibt es für Funktionen, deren
  allgemeinen Typ wir schon *kennen*, wie `map` oder `id`. Darum hat `id id` einen Typ. Der Parameter `x`
  steht dagegen im Rumpf für *einen* Wert, dessen Typ wir erst suchen. Beide Vorkommen haben
  also denselben Typ `t`.
]

#quiz(
  [Welche beiden Typen unifizieren wir, um den Typ von `Just not` zu bestimmen?],
  choice[`a -> Maybe a` und `Bool -> Bool`][Das wären die Typen von Funktion und Argument. Gesucht ist aber
    eine Funktion, die dieses *Argument annimmt*.],
  choice(correct: true)[`a -> Maybe a` und `(Bool -> Bool) -> r`][Genau: Für `r` kommt `Maybe (Bool -> Bool)`
    heraus.],
  choice[`a -> Maybe a` und `Bool -> Bool -> r`][Die Klammern fehlen. `Bool -> Bool -> r` nimmt zuerst ein `Bool`
    an, keine Funktion.],
)

#quiz(
  [Für `id id` unifizieren wir `a1 -> a1` mit `(a2 -> a2) -> r`. Was kommt für `r` heraus?],
  choice["fail", wie bei `\x -> x x`][`id` hat einen bekannten allgemeinen Typ, also bekommt jedes Vorkommen eigene
    Variablen. Darum schlägt der Vorkommenstest nicht an.],
  choice[`a1`][`a1` wurde in der ersten Runde gebunden. Ersetze es überall.],
  choice(correct: true)[`a2 -> a2`][Genau: Erst wird `a1` zu `a2 -> a2`, und damit auch das Ergebnis.],
)

#practice("most-general-types")
