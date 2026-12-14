Was du in Haskell programmieren kannst, kannst du fast Zeile für Zeile in
Prolog aufschreiben. Datentypen werden zu Termen, und eine Funktion wird zu
einer Relation, deren letzte Stelle das Ergebnis ist. Das zeigen wir an einem
Auswerter für arithmetische Ausdrücke. Dabei benutzen wir die Relationen nur in
eine Richtung, die der Funktion. Was Relationen darüber hinaus können, hat
#xref("relationen-statt-funktionen") gezeigt.

= Datentypen als Terme

In Haskell beschreiben wir Ausdrücke mit einem algebraischen Datentyp:

```haskell
data Expr = Num Int
          | Add Expr Expr
          | Mul Expr Expr
  deriving Show
```

Der Ausdruck $1 + 2 dot 3$ ist dann der Wert

```haskell
Add (Num 1) (Mul (Num 2) (Num 3))
```

In Prolog schreiben wir denselben Ausdruck als _Term_:

```prolog
add(num(1), mul(num(2), num(3)))
```

Ein Term ist ein Name mit Argumenten in Klammern, und die Argumente sind
wieder Terme. Das ist genau die Baumstruktur, die ein Konstruktor in Haskell
aufbaut. Wir schreiben den Namen klein, denn großgeschrieben wäre er eine
Variable, und die Argumente in Klammern, durch Kommas getrennt. Ein Konstruktor
ohne Argumente wird zu einem Atom: Aus ```haskell Nothing``` wird `nothing`, aus ```haskell True```
wird `true`.

Einen Unterschied gibt es: Prolog hat keine Typen. Wir müssen ```haskell Expr``` nirgends
deklarieren, und nichts hindert uns daran, einen Term wie
`add(num(1), banana)` hinzuschreiben. Wenn wir festhalten wollen, welche Terme
Ausdrücke sind, beschreiben wir das selbst mit einem Prädikat, das für jeden
Konstruktor eine Klausel hat:

```prolog
expr(num(X)) :- integer(X).
expr(add(E1, E2)) :- expr(E1), expr(E2).
expr(mul(E1, E2)) :- expr(E1), expr(E2).
```

Die erste Klausel übernimmt die Rolle von ```haskell Int``` in ```haskell Num Int```: Das eingebaute
Prädikat `integer/1` gilt genau dann, wenn sein Argument eine ganze Zahl ist.
Die beiden anderen Klauseln verlangen, dass beide Teilausdrücke wieder
Ausdrücke sind, so wie ```haskell Add Expr Expr```. Damit liefert
`?- expr(add(num(1), mul(num(2), num(3)))).` die Antwort `true`, während
`?- expr(add(num(1), banana)).` und `?- expr(num(eins)).` die Antwort `false`
liefern. Anders als ein Typ in Haskell wird dieses Prädikat aber nur geprüft,
wenn wir es ausdrücklich aufrufen.

#quiz(
  [Wie schreiben wir den Haskell-Wert ```haskell Mul (Add (Num 1) (Num 2)) (Num 3)``` als Prolog-Term?],
  choice[`Mul(Add(Num(1), Num(2)), Num(3))`][Namen, die mit einem Großbuchstaben beginnen, sind in Prolog Variablen. Eine Variable kann nicht vor einer Klammer stehen.],
  choice[`mul add(num(1), num(2)) num(3)`][In Prolog stehen die Argumente in Klammern hinter dem Namen, durch Kommas getrennt.],
  choice(correct: true)[`mul(add(num(1), num(2)), num(3))`][Genau: Jeder Konstruktor wird zu einem kleingeschriebenen Namen, seine Argumente stehen in Klammern dahinter.],
)

= Funktionen als Relationen

Nun werten wir Ausdrücke aus. In Haskell schreiben wir für jeden Konstruktor
eine Gleichung:

```haskell
eval :: Expr -> Int
eval (Num n)     = n
eval (Add e1 e2) = eval e1 + eval e2
eval (Mul e1 e2) = eval e1 * eval e2
```

In Prolog gibt es keine Funktionen, die einen Wert zurückgeben. Wir beschreiben
stattdessen die Relation zwischen einem Ausdruck und seinem Wert: `eval(E, V)`
soll gelten, wenn `V` der Wert von `E` ist. Die einstellige Funktion `eval`
wird so zu einer zweistelligen Relation. Die zusätzliche, letzte Stelle nimmt
das Ergebnis auf.

Damit der Vergleich leichter fällt, geben wir in Haskell den Zwischenergebnissen
mit ```haskell let``` Namen. Dann entsprechen sich beide Seiten fast Zeichen für Zeichen:

#grid(
  columns: (1fr, 1fr),
  column-gutter: 1.5em,
  [
    *Haskell*
    ```haskell
    eval (Num n) = n
    ```
  ],
  [
    *Prolog*
    ```prolog
    eval(num(N), N).
    ```
  ],
  [
    ```haskell
    eval (Add e1 e2) =
      let v1 = eval e1
          v2 = eval e2
      in v1 + v2
    ```
  ],
  [
    ```prolog
    eval(add(E1, E2), V) :-
      eval(E1, V1),
      eval(E2, V2),
      V is V1 + V2.
    ```
  ],
  [
    ```haskell
    eval (Mul e1 e2) =
      let v1 = eval e1
          v2 = eval e2
      in v1 * v2
    ```
  ],
  [
    ```prolog
    eval(mul(E1, E2), V) :-
      eval(E1, V1),
      eval(E2, V2),
      V is V1 * V2.
    ```
  ],
)

Jede Gleichung wird zu einer Klausel, und die Muster auf der linken Seite
stehen unverändert im Kopf. Drei Dinge ändern sich:

- *Das Ergebnis bekommt einen Namen.* Was in Haskell rechts vom ```haskell =``` steht, steht
  in Prolog an der letzten Stelle des Kopfes. Im ersten Fall ist das einfach
  `N`: Der Wert von `num(N)` ist `N`. In den anderen Fällen ist es `V`, und
  der Rumpf sorgt dafür, dass `V` den richtigen Wert bekommt.
- *Aus Aufrufen werden Literale, die nacheinander bewiesen werden.* Ein Aufruf
  wie `eval(E1, V1)` hat keinen Wert, den wir in einen größeren Ausdruck
  einsetzen könnten. Darum bekommt jedes Zwischenergebnis einen Namen (`V1`,
  `V2`), wie mit ```haskell let``` in Haskell, und die Aussagen im Rumpf, die _Literale_,
  stehen durch Kommas getrennt hintereinander. Prolog beweist sie von links
  nach rechts. Das erinnert an ein imperatives Programm, das eine Folge von
  Anweisungen der Reihe nach ausführt: erst `V1` berechnen, dann `V2`, dann
  `V`. Ein Unterschied ist aber wichtig: Jedes Literal ist eine Aussage, die
  gelten muss. Lässt sich eines nicht beweisen, bricht Prolog die Klausel an
  dieser Stelle ab, und die Literale dahinter werden gar nicht erst versucht.
  Das nutzen wir gleich aus.
- *Rechnen mit Zahlen geht über `is`.* `V is V1 + V2` rechnet den Ausdruck auf
  der rechten Seite aus und setzt das Ergebnis für `V` ein. Dazu müssen `V1` und
  `V2` schon Zahlen sein. Wie `is` genau arbeitet, sehen wir in
  #xref("is-purpose").

Die Anfrage stellen wir so, wie wir in Haskell die Funktion aufrufen würden:
alle Stellen bis auf die letzte bekannt.

```prolog
?- eval(add(num(1), mul(num(2), num(3))), V).
V = 7.
```

= ```haskell Maybe``` als Term

Nun nehmen wir die Division dazu. Durch die Null können wir nicht teilen, darum
liefert `eval` in Haskell jetzt einen ```haskell Maybe```-Wert. Jeder Fall muss prüfen, ob
die Teilausdrücke einen Wert hatten, und ein ```haskell Nothing``` weiterreichen. Ohne
Monaden schreiben wir das mit einer Hilfsfunktion ```haskell combine```, die zwei
```haskell Maybe```-Werte mit einer Rechenoperation verknüpft. Welche Operation gemeint
ist, sagt ein kleiner Datentyp ```haskell Op```:

```haskell
data Expr = Num Int
          | Add Expr Expr
          | Mul Expr Expr
          | Div Expr Expr
  deriving Show

data Op = Plus | Times | Over

eval :: Expr -> Maybe Int
eval (Num n)     = Just n
eval (Add e1 e2) = combine Plus  (eval e1) (eval e2)
eval (Mul e1 e2) = combine Times (eval e1) (eval e2)
eval (Div e1 e2) = combine Over  (eval e1) (eval e2)

combine :: Op -> Maybe Int -> Maybe Int -> Maybe Int
combine op (Just v1) (Just v2) = apply op v1 v2
combine _  (Just _)  Nothing   = Nothing
combine _  Nothing   _         = Nothing

apply :: Op -> Int -> Int -> Maybe Int
apply Plus  v1 v2 = Just (v1 + v2)
apply Times v1 v2 = Just (v1 * v2)
apply Over  _  0  = Nothing
apply Over  v1 v2 = Just (v1 `div` v2)
```

Mit dem Rezept von oben übersetzen wir das Programm Gleichung für Gleichung.
```haskell Maybe``` wird dabei zu Termen, wie in #xref("prolog-tree-term"): ```haskell Nothing``` wird
zum Atom `nothing`, ```haskell Just v``` zum Term `just(V)`, und die Konstruktoren von ```haskell Op```
werden zu den Atomen `plus`, `times` und `over`.

```prolog
eval(num(N), just(N)).
eval(add(E1, E2), R) :- eval(E1, R1), eval(E2, R2), combine(plus, R1, R2, R).
eval(mul(E1, E2), R) :- eval(E1, R1), eval(E2, R2), combine(times, R1, R2, R).
eval(div(E1, E2), R) :- eval(E1, R1), eval(E2, R2), combine(over, R1, R2, R).

combine(Op, just(V1), just(V2), R) :- apply(Op, V1, V2, R).
combine(_, just(_), nothing, nothing).
combine(_, nothing, _, nothing).

apply(plus, V1, V2, just(V)) :- V is V1 + V2.
apply(times, V1, V2, just(V)) :- V is V1 * V2.
apply(over, _, 0, nothing).
apply(over, V1, V2, just(V)) :- V2 =\= 0, V is V1 // V2.
```

Der Unterstrich `_` ist wie in Haskell eine Variable, deren Wert uns nicht
interessiert. `V2 =\= 0` gilt, wenn die Zahl `V2` ungleich null ist, und `//`
ist die ganzzahlige Division.

```prolog
?- eval(div(num(6), add(num(1), num(2))), R).
R = just(2).

?- eval(add(num(1), div(num(6), num(0))), R).
R = nothing.
```

An einer Stelle reicht das mechanische Übersetzen nicht: In der letzten
Klausel von `apply` steht die Bedingung `V2 =\= 0`, die in Haskell fehlt.
Haskell probiert die Gleichungen von oben nach unten und nimmt die _erste_, die
passt. Die Gleichung ```haskell apply Over v1 v2``` wird für ```haskell v2 == 0``` also nie
erreicht. Prolog dagegen probiert _alle_ Klauseln, deren Kopf passt, und jede
liefert eine Antwort. Ohne die Bedingung bekämen wir für `over` und `0` erst
`R = nothing` und danach einen Fehler, weil `is` durch null teilen soll. Die
Klauseln eines Prädikats sollten sich darum nicht überschneiden, wenn es wie
eine Funktion genau ein Ergebnis haben soll. Aus demselben Grund steht bei
`combine` das Muster `just(_), nothing` statt eines allgemeinen `_, nothing`.

#quiz(
  [In Haskell würden wir ```haskell combine``` eher so schreiben: ```haskell combine op (Just v1) (Just v2) = apply op v1 v2``` und ```haskell combine _ _ _ = Nothing```. Was liefert die wörtliche Übersetzung mit den Klauseln `combine(Op, just(V1), just(V2), R) :- apply(Op, V1, V2, R).` und `combine(_, _, _, nothing).` für `?- combine(plus, just(1), just(2), R).`?],
  choice[Nur `R = just(3)`][Das wäre in Haskell so, denn dort gilt die erste passende Gleichung. Prolog probiert aber auch die zweite Klausel.],
  choice(correct: true)[Erst `R = just(3)`, dann `R = nothing`][Genau: Der Kopf `combine(_, _, _, nothing)` passt auf jede Anfrage, also auch auf diese. Die Relation ordnet `just(1)` und `just(2)` dann zwei Ergebnisse zu, und eines davon ist falsch.],
  choice[Nur `R = nothing`][Die erste Klausel passt und liefert `R = just(3)`. Prolog verwirft eine Antwort nicht, weil eine spätere Klausel auch passt.],
)

= Fehlschlag statt ```haskell Maybe```

Das Programm funktioniert, aber in Prolog geht es kürzer. In Haskell nimmt uns
die ```haskell Maybe```-Monade das Weiterreichen von ```haskell Nothing``` ab, wie in
#xref("eval-errors"):

```haskell
eval :: Expr -> Maybe Int
eval (Num n)     = Just n
eval (Add e1 e2) = do
  v1 <- eval e1
  v2 <- eval e2
  Just (v1 + v2)
eval (Mul e1 e2) = do
  v1 <- eval e1
  v2 <- eval e2
  Just (v1 * v2)
eval (Div e1 e2) = do
  v1 <- eval e1
  v2 <- eval e2
  if v2 == 0 then Nothing else Just (v1 `div` v2)
```

In Prolog brauchen wir dafür keine Monade. Wir nehmen die drei Klauseln vom
Anfang des Abschnitts "Funktionen als Relationen", ganz ohne `just` und
`nothing`, und fügen eine vierte hinzu:

```prolog
eval(num(N), N).
eval(add(E1, E2), V) :- eval(E1, V1), eval(E2, V2), V is V1 + V2.
eval(mul(E1, E2), V) :- eval(E1, V1), eval(E2, V2), V is V1 * V2.
eval(div(E1, E2), V) :- eval(E1, V1), eval(E2, V2), V2 =\= 0, V is V1 // V2.
```

Ein ```haskell Maybe``` brauchen wir nicht, denn eine Relation muss nicht für jede Eingabe
gelten. Für `div(num(6), num(0))` gibt es einfach keinen Wert `V`: Das Literal
`V2 =\= 0` lässt sich nicht beweisen, Prolog bricht die Klausel ab, und die
Anfrage schlägt fehl:

#tabs(label: "Ausdruck",
  tab("6 / (1 + 2)")[
    ```haskell
    ghci> eval (Div (Num 6) (Add (Num 1) (Num 2)))
    Just 2
    ```
    ```prolog
    ?- eval(div(num(6), add(num(1), num(2))), V).
    V = 2.
    ```
  ],
  tab("1 + 6 / 0")[
    ```haskell
    ghci> eval (Add (Num 1) (Div (Num 6) (Num 0)))
    Nothing
    ```
    ```prolog
    ?- eval(add(num(1), div(num(6), num(0))), V).
    false.
    ```
  ],
)

Die beiden Programme entsprechen sich Zeile für Zeile:

#table(
  columns: 2,
  table.header([Haskell], [Prolog]),
  [```haskell v1 <- eval e1```], [`eval(E1, V1)`],
  [Ergebnis ```haskell Just x```], [die Anfrage gilt mit `V = x`],
  [Ergebnis ```haskell Nothing```], [die Anfrage schlägt fehl],
  [```haskell if v2 == 0 then Nothing else …```], [`V2 =\= 0, …`],
  [```haskell do``` reicht ```haskell Nothing``` weiter], [lässt sich ein Literal nicht beweisen, bricht die Klausel ab],
)

Was die ```haskell Maybe```-Monade in Haskell für uns erledigt, ist in Prolog schon
eingebaut: Eine Konjunktion gilt nur, wenn alle ihre Teile gelten. Schlägt
`eval(E1, V1)` fehl, versucht Prolog `eval(E2, V2)` gar nicht erst.

#quiz(
  [In Haskell könnten wir den Fall auch mit einer eigenen Gleichung abfangen, etwa ```haskell safeDiv _ 0 = Nothing```. Wie sieht die passende Klausel für `safe_div/3` in Prolog aus?],
  choice[`safe_div(_, 0, nothing).`][Dann gälte `safe_div(6, 0, nothing)`, und `nothing` wäre ein Ergebnis wie jede Zahl. Wer `safe_div` aufruft, müsste es wie in Haskell eigens prüfen.],
  choice[`safe_div(_, 0, _) :- false.`][So eine Klausel ist erlaubt, ändert aber nichts: Sie gilt nie. Sie kann höchstens als Kommentar dienen.],
  choice(correct: true)[Es gibt keine: Für die Division durch null lassen wir die Klausel einfach weg.][Genau: Wofür keine Klausel gilt, das schlägt fehl. Die Klausel `safe_div(X, Y, Z) :- Y =\= 0, Z is X // Y.` deckt alle anderen Fälle ab.],
)

= Nur fast eine Relation

Die Übersetzung ist mechanisch, und sie funktioniert in die Richtung, in der
wir die Funktion aus Haskell kennen. In #xref("relationen-statt-funktionen")
haben wir aber Relationen in alle Richtungen benutzt. Fragen wir `eval` nach
einem Ausdruck mit dem Wert 3, bekommen wir zuerst eine passende Antwort und
dann einen Fehler:

```prolog
?- eval(E, 3).
E = num(3) ;
ERROR: Arguments are not sufficiently instantiated
```

Die zweite Klausel ruft `eval(E1, V1)` mit unbekanntem `E1` auf und landet
schließlich bei `V is V1 + V2`, ohne dass `V1` und `V2` Zahlen sind. `is` kann
nur vorwärts rechnen. Die Strukturen, also die Terme, den Fehlschlag und das
Weiterreichen von Zwischenergebnissen, übersetzt Prolog in Relationen, die in
jede Richtung funktionieren. Bei den eingebauten Rechenoperationen bleibt es
bei der einen Richtung. Wie man Zahlen ohne `is` als Terme darstellt, sodass
auch das Rechnen umkehrbar wird, sehen wir in #xref("peano").

#draft-note[Widget idea: Haskell and Prolog side by side, clicking a Haskell equation highlights the matching clause, and each nested call highlights its intermediate variable.]

#practice("functions-as-relations", "bool-functions", "prolog-tree-term")
