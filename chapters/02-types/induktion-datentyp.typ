Du sollst eine Funktion schreiben und weißt nicht, wie du anfangen sollst? Dann
schau dir die Typen der Argumente an. Sie sagen dir, welche Fälle es gibt, und
oft auch, wo die rekursiven Aufrufe hingehören. Dieses Vorgehen heißt
_Induktion über den Datentyp_. In dieser Lektion geht es darum, wie es
funktioniert und warum du dem Ergebnis vertrauen kannst.

= Ein Datentyp besteht aus Konstruktoren

Als Beispiel dient eine Liste von ganzen Zahlen:

```haskell
data IntList = Nil | Cons Int IntList
```

Die Deklaration liest du so: Eine `IntList` ist

- entweder leer, geschrieben `Nil`,
- oder eine Zahl vor einer weiteren `IntList`, geschrieben `Cons x xs`.

Andere Listen gibt es nicht. `Nil` und `Cons` heißen _Datenkonstruktoren_. Die
Liste mit den Zahlen 3 und 7 ist der Wert `Cons 3 (Cons 7 Nil)`.

Im zweiten Fall kommt `IntList` selbst wieder vor. Der Datentyp ist also
_rekursiv_: Größere Listen entstehen aus kleineren.

// #remark[
//   Eigene Datentypen sind das Thema des nächsten Kapitels. Hier genügt es, wenn du die Deklaration lesen kannst. Haskells
//   eingebaute Listen sind genauso aufgebaut: `[]` entspricht `Nil`, und `x : xs` entspricht `Cons x xs`.
// ]

= Eine Regel pro Konstruktor

Wir wollen alle Zahlen einer Liste addieren. Weil jede Liste mit `Nil` oder mit `Cons` gebaut ist, genügen zwei Regeln.
Wähle aus, was du vergleichen willst.

#compare(
  pairs: (nil: "Die leere Liste", cons: "Element und Rest", rec: "Die Rekursion"),
  notes: (
    nil: [`Nil` hat keine Felder. Die Regel gibt das Ergebnis direkt an: Die leere Summe ist `0`. So eine Regel heißt
      _Basisfall_.],
    cons: [`Cons` hat zwei Felder. Das Muster `Cons x xs` gibt ihnen Namen, und rechts dürfen wir beide benutzen.],
    rec: [Wo der Datentyp sich selbst enthält, ruft sich die Funktion selbst auf. So eine Regel heißt _induktiver
      Fall_.],
  ),
  [```
    data IntList
      = [[nil|Nil]]
      | [[cons|Cons Int]] [[rec|IntList]]
    ```],
  [```
    sumList :: IntList -> Int
    sumList [[nil|Nil]]         = [[nil|0]]
    sumList ([[cons|Cons x xs]]) = [[cons|x +]] [[rec|sumList xs]]
    ```],
)

Die Funktion hat dieselbe Form wie der Datentyp. Darum gehören rekursive Datentypen und induktiv definierte Funktionen
zusammen: Der Datentyp beschreibt, wie ein Wert aufgebaut wird, und die Funktion folgt diesem Aufbau.

#draft-note[Widget-Idee: Datentyp und Regeln nebeneinander, aber zum Selberbauen. Man klickt auf einen Konstruktor, und
die linke Seite der passenden Regel entsteht, mit einem Vorschlag für den rekursiven Aufruf pro rekursivem Feld. Dazu
mehrere Datentypen zur Auswahl (`Bool`, `IntList`, `Tree`).]

= Wenn du nicht weißt, wie du anfangen sollst

Das Muster zerlegt ein Problem in kleinere Teilprobleme. Versuche es mit dieser Aufgabe: Kommt eine Zahl in einer Liste
vor? Überlege dir bei jedem Schritt zuerst selbst, was kommt.

#steps(
  step(label: "Typ")[
    Was geht hinein, was kommt heraus?

    ```haskell
    contains :: Int -> IntList -> Bool
    ```
  ],
  step(label: "Regeln")[
    Schreibe für jeden Konstruktor von `IntList` eine linke Seite auf. Darüber musst du kaum nachdenken, denn sie folgt
    aus dem Datentyp.

    ```haskell
    contains :: Int -> IntList -> Bool
    contains y Nil         = ...
    contains y (Cons x xs) = ...
    ```
  ],
  step(label: "Basisfall")[
    Kommt `y` in der leeren Liste vor? Nein.

    ```haskell
    contains :: Int -> IntList -> Bool
    contains y Nil         = False
    contains y (Cons x xs) = ...
    ```
  ],
  step(label: "Teilproblem")[
    Im zweiten Fall haben wir `x`, `xs` und dazu `contains y xs`, die Antwort für den Rest. Nimm an, dass diese Antwort
    stimmt. Es bleibt nur noch eine kleine Frage: Wie wird daraus die Antwort für die ganze Liste?
  ],
  step(label: "Induktiver Fall")[
    `y` kommt in `Cons x xs` vor, wenn es das erste Element ist oder im Rest vorkommt.

    ```haskell
    contains :: Int -> IntList -> Bool
    contains y Nil         = False
    contains y (Cons x xs) = x == y || contains y xs
    ```
  ],
)

Aus der Frage "Wie durchsuche ich eine Liste?" sind zwei einfachere geworden: "Was gilt für die leere Liste?" und "Was
ändert ein Element mehr?".

= Ein anderer Datentyp, dasselbe Vorgehen

Das funktioniert nicht nur mit Listen. Ein Baum ist hier entweder ein Blatt mit einer Zahl oder ein Knoten mit zwei
Teilbäumen:

```haskell
data Tree = Leaf Int | Node Tree Tree
```

`Node` enthält _zwei_ Bäume, also bekommen wir auch zwei Teilergebnisse. Die Höhe eines Baums ist damit schnell
definiert:

```haskell
height :: Tree -> Int
height (Leaf _)   = 0
height (Node l r) = 1 + max (height l) (height r)
```

#quiz(
  [Wir wollen die Blätter eines Baums zählen: `leaves :: Tree -> Int`. Der Basisfall ist `leaves (Leaf _) = 1`. Wie
    lautet der induktive Fall?],
  choice[`leaves (Node l r) = 1 + leaves l + leaves r`][Das zählt den Knoten mit. Ein `Node` ist aber selbst kein Blatt.],
  choice(correct: true)[`leaves (Node l r) = leaves l + leaves r`][Genau. Angenommen, beide Teilergebnisse stimmen. Dann
    müssen wir sie nur noch addieren.],
  choice[`leaves (Node l r) = leaves (Node r l)`][Der Baum wird nicht kleiner. Die Funktion vertauscht endlos die
    Teilbäume und liefert nie ein Ergebnis.],
)

= Mindestens eine Regel pro Konstruktor

Manchmal reicht eine Regel pro Konstruktor nicht. Ob eine Liste aufsteigend sortiert ist, sehen wir erst, wenn wir zwei
benachbarte Elemente vergleichen. Darum teilen wir den Fall `Cons` noch einmal auf, je nachdem, wie der Rest aussieht:

```haskell
sorted :: IntList -> Bool
sorted Nil                  = True
sorted (Cons _ Nil)         = True
sorted (Cons x (Cons y ys)) = x <= y && sorted (Cons y ys)
```

Auch hier ist jeder Konstruktor abgedeckt, und der rekursive Aufruf bekommt den Rest der Liste. Umgekehrt kann eine Regel
mit `_` mehrere Konstruktoren auf einmal behandeln. Wichtig ist, dass kein Fall fehlt.

= Induktion über mehrere Parameter

Sind zwei Listen gleich? Jetzt hängt das Ergebnis vom Aufbau _beider_ Argumente ab. Für jedes gibt es zwei Konstruktoren,
zusammen also $2 dot 2 = 4$ Kombinationen:

#table(
  columns: 3,
  table.header([], [`Nil`], [`Cons y ys`]),
  [`Nil`], [gleich], [verschieden],
  [`Cons x xs`], [verschieden], [erste Elemente und Reste vergleichen],
)

Die beiden Fälle "verschieden" fassen wir in einer Regel zusammen:

```haskell
equal :: IntList -> IntList -> Bool
equal Nil         Nil         = True
equal (Cons x xs) (Cons y ys) = x == y && equal xs ys
equal _           _           = False
```

Du kannst dir beide Argumente zusammen als _ein_ Paar vorstellen, also als Wert eines Produkttyps. Seine Fälle sind alle
Kombinationen der Fälle seiner Bestandteile.

Nicht jeder Parameter braucht eine Fallunterscheidung. Wenn wir zwei Listen aneinanderhängen, genügt die Induktion über
die erste:

```haskell
append :: IntList -> IntList -> IntList
append Nil         ys = ys
append (Cons x xs) ys = Cons x (append xs ys)
```

Die zweite Liste wird unverändert übernommen. Wie sie aufgebaut ist, spielt keine Rolle. Auch bei `contains` haben wir die
gesuchte Zahl nur weitergereicht.

= Datentypen ohne Rekursion

Viele Datentypen sind nicht rekursiv, zum Beispiel `Bool`:

```haskell
data Bool = False | True

not :: Bool -> Bool
not False = True
not True  = False
```

Das Vorgehen bleibt gleich: eine Regel pro Konstruktor. Einen rekursiven Aufruf gibt es aber nicht, weil kein Konstruktor
einen weiteren `Bool` enthält.

#remark[
  Streng genommen ist `not` deshalb nicht induktiv definiert, sondern nur durch Fallunterscheidung. Du kannst es aber als
  Grenzfall sehen: eine Induktion, die nur aus Basisfällen besteht.
]

= Induktion und Rekursion

Die beiden Begriffe werden oft gleich verwendet, meinen aber Verschiedenes:

- _Rekursion_ heißt, dass eine Definition sich selbst benutzt. Womit sich eine Funktion aufruft, ist dabei egal.
- _Induktion_ folgt dem Aufbau der Daten: Wir geben die Antwort für die kleinsten Werte an und sagen, wie aus den
  Antworten für die Teile die Antwort für das Ganze wird.

Eine induktiv definierte Funktion über einem rekursiven Datentyp setzen wir in Haskell mit Rekursion um. Andersherum gilt
das nicht. Diese Funktion ist rekursiv, folgt aber keinem Datentyp:

```haskell
collatz :: Int -> Int
collatz 1 = 0
collatz n
  | even n    = 1 + collatz (n `div` 2)
  | otherwise = 1 + collatz (3 * n + 1)
```

Für ungerade `n` wird das Argument sogar größer. Ob `collatz` für jede positive Zahl ein Ergebnis liefert, ist ein
#link("https://de.wikipedia.org/wiki/Collatz-Problem")[offenes Problem der Mathematik]. Bei `sumList` stellt sich die
Frage nicht: Jeder Aufruf bekommt eine kürzere Liste, und eine endliche Liste ist irgendwann leer.

#remark[
  Auch über natürliche Zahlen kannst du Funktionen induktiv definieren, obwohl `Int` nicht so deklariert ist. Stell dir
  vor, jede natürliche Zahl ist entweder `0` oder der Nachfolger einer kleineren. Dann ist `0` der Basisfall, und der Fall
  `n` benutzt das Ergebnis für `n - 1`. Für negative Zahlen gilt das nicht: Von ihnen aus erreichst du die `0` nie.
]

#quiz(
  [Welche Funktion ist induktiv über `IntList` definiert?],
  choice[`f xs = f (Cons 0 xs)`][Das ist Rekursion, aber die Liste wird bei jedem Aufruf länger. Einen Basisfall gibt es
    auch nicht.],
  choice(correct: true)[`f Nil = Nil` und `f (Cons x xs) = Cons (2 * x) (f xs)`][Genau: eine Regel pro Konstruktor, und der
    rekursive Aufruf bekommt den Rest `xs`. Die Funktion verdoppelt jedes Element.],
  choice[`f Nil = 0` und `f (Cons x xs) = f (Cons x xs)`][Für jeden Konstruktor gibt es eine Regel, aber der rekursive Aufruf
    bekommt dieselbe Liste noch einmal. So kommt nie ein Ergebnis heraus.],
)

= Das Problem wird kleiner

Was passiert, wenn wir `sumList (Cons 3 (Cons 7 Nil))` ausrechnen? In jedem Schritt ersetzen wir einen Aufruf durch die
rechte Seite der passenden Regel.

#steps(
  step(label: "Das ganze Problem")[
    ```haskell
    sumList (Cons 3 (Cons 7 Nil))
    ```
    Das Argument ist mit `Cons` gebaut, also passt die zweite Regel mit `x = 3` und `xs = Cons 7 Nil`.
  ],
  step(label: "Ein Element weniger")[
    ```haskell
    3 + sumList (Cons 7 Nil)
    ```
    Übrig bleibt dieselbe Frage für eine kürzere Liste. Wieder passt die zweite Regel.
  ],
  step(label: "Noch eins weniger")[
    ```haskell
    3 + (7 + sumList Nil)
    ```
    Jetzt ist die Liste leer, und der Basisfall passt.
  ],
  step(label: "Basisfall")[
    ```haskell
    3 + (7 + 0)
    ```
    Es gibt keinen Aufruf mehr. Jetzt setzen wir die Teilergebnisse zusammen.
  ],
  step(label: "Ergebnis")[
    ```haskell
    10
    ```
  ],
)

#draft-note[Widget-Idee: Die Auswertung als schrumpfendes Problem. Die Liste oder der Baum steht als Bild da, jeder
Schritt löst einen Konstruktor ab, und die offenen Teilprobleme stapeln sich. Auf dem Rückweg füllen sich die
Teilergebnisse. Eingabe und Funktion (`sumList`, `append`, `height`) sind wählbar.]

#draft-note[Widget-Idee: Haskell-Code in der Lektion ausführen. Die Definitionen der Lektion sind geladen und änderbar, und
eigene Ausdrücke wie `sumList (append xs ys)` lassen sich auswerten.]

= Dem rekursiven Aufruf vertrauen

Beim Schreiben brauchst du diese Schritte nicht im Kopf durchzuspielen. Nimm stattdessen an, dass der rekursive Aufruf für
das kleinere Teilproblem das richtige Ergebnis liefert. Dann bleiben drei Fragen:

+ Stimmen die Basisfälle?
+ Stimmt das Ergebnis im induktiven Fall, _wenn_ die rekursiven Aufrufe stimmen?
+ Bekommt (fast) jeder rekursive Aufruf einen kleineren Teil des Arguments?

Wenn du alle drei mit Ja beantwortest, ist die Funktion für jeden endlichen Wert korrekt. Vielleicht kommt dir das bekannt
vor: Es ist ein Beweis durch Induktion, und die Annahme über den rekursiven Aufruf ist die _Induktionsvoraussetzung_.

Beweisen wir so eine Eigenschaft. Für alle endlichen Listen `xs` und `ys` soll gelten:

```haskell
sumList (append xs ys) = sumList xs + sumList ys
```

Auch der Beweis hat einen Fall pro Konstruktor. Wir führen ihn über `xs`, weil `append` induktiv über die erste Liste
definiert ist.

#steps(
  step(label: "Basisfall")[
    Sei `xs = Nil`.

    ```text
      sumList (append Nil ys)
    = sumList ys                 -- append, 1. Regel
    = 0 + sumList ys             -- 0 ist neutral
    = sumList Nil + sumList ys   -- sumList, 1. Regel
    ```
  ],
  step(label: "Induktionsvoraussetzung")[
    Für eine feste Liste `xs` und jede Liste `ys` nehmen wir an:

    ```text
    sumList (append xs ys) = sumList xs + sumList ys
    ```
  ],
  step(label: "Induktionsschritt")[
    Dann gilt die Eigenschaft auch für `Cons x xs`:

    ```text
      sumList (append (Cons x xs) ys)
    = sumList (Cons x (append xs ys))    -- append, 2. Regel
    = x + sumList (append xs ys)         -- sumList, 2. Regel
    = x + (sumList xs + sumList ys)      -- Voraussetzung
    = (x + sumList xs) + sumList ys      -- (+) ist assoziativ
    = sumList (Cons x xs) + sumList ys   -- sumList, 2. Regel
    ```
  ],
)

Fast jeder Schritt setzt nur eine Regel des Programms ein. Das geht, weil die Regeln Gleichungen sind: Wir dürfen die
linke Seite überall durch die rechte ersetzen und umgekehrt.

#quiz(
  [Jemand schreibt `sumList Nil = 1` und lässt die zweite Regel, wie sie ist. Was passiert?],
  choice[Nur das Ergebnis für die leere Liste ist falsch.][Jede Auswertung endet beim Basisfall. Rechne
    `sumList (Cons 3 Nil)` nach.],
  choice(correct: true)[Das Ergebnis ist für jede endliche Liste um 1 zu groß.][Genau. Der induktive Fall stimmt, aber nur
    unter der Annahme, dass der rekursive Aufruf stimmt. Der Fehler im Basisfall wandert in jedes Ergebnis.],
  choice[Die Auswertung endet nicht mehr.][Die Liste wird weiterhin kürzer, und der Basisfall wird erreicht. Nur sein
    Ergebnis ist falsch.],
)

= Beschreiben statt befehlen

In einer imperativen Sprache würdest du die Summe wahrscheinlich mit einer Schleife berechnen:

#columns(2, gutter: 1em)[
  ```py
  def sum_list(xs):
    s = 0
    for x in xs:
      s += x
    return s
  ```
  #colbreak()
  ```haskell
  sumList :: IntList -> Int
  sumList Nil         = 0
  sumList (Cons x xs) = x + sumList xs
  ```
]

Links stehen Anweisungen: Setze `s` auf 0, nimm das nächste Element, erhöhe `s`. Das Programm sagt, was nacheinander zu _tun_
ist. Rechts stehen Aussagen: Die Summe der leeren Liste _ist_ 0, und die Summe von `Cons x xs` _ist_ `x` plus die Summe von
`xs`.

Das merkst du auch beim Beweisen. Natürlich lässt sich auch die Schleife als korrekt nachweisen. Weil sich `s` ständig
ändert, brauchst du dafür aber zuerst eine Aussage, die vor und nach jedem Durchlauf gilt, eine _Schleifeninvariante_:
"`s` ist die Summe der bisher besuchten Elemente." Im Haskell-Programm musst du keine solche Aussage suchen. Was der
rekursive Aufruf liefern soll, weißt du schon, denn es ist die Aufgabe der Funktion selbst.

= Zusammenfassung

Wenn du eine Funktion über einem Datentyp definieren willst:

+ Schreibe den Typ der Funktion auf.
+ Schreibe für jeden Konstruktor eine linke Seite auf. Bei mehreren Parametern überlege, über welche du die Induktion
  führst.
+ Löse die Basisfälle.
+ Nimm im induktiven Fall an, dass die rekursiven Aufrufe auf den Teilen stimmen, und setze ihre Ergebnisse zusammen.

Nicht jede Funktion passt in dieses Muster, aber es ist fast immer ein guter erster Versuch.

#practice("define-functions", "int-list-length")
