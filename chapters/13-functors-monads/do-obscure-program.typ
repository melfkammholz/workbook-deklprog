Das folgende Programm soll so etwas wie dies tun: Lies ein Zeichen. Ist es ein `y`, lies eine Zahl und gib sie um
eins erhöht aus. Sonst lies zwei Zeilen, gib sie hintereinander aus und fang von vorn an. Leider ist es ziemlich
verkorkst.

```haskell
main :: IO ()
main = do
  let x = getLine
  _ <- putStrLn ""
  return 0
  () <- putStr ""
  if getChar == 'y'
    then
      print (x + 1)
      pure ()
    else
      let z = getLine
      print =<< (return (++) <$> x <*> z)
      main
```

+ Welche Zeilen sind fehlerhaft und warum? Der Compiler meldet die Fehler nicht alle auf einmal: Behebe einen, dann
  meldet er den nächsten.
+ Welche Zeilen sind korrekt, aber überflüssig oder seltsam? Welche davon kannst du löschen, ohne dass sich das
  Verhalten ändert?
+ Schreibe ein korrektes Programm, das tut, was das Programm vermutlich tun soll.

#hint[
  Übersetze die Zweige von `if` gedanklich ohne `do`. Was ist `print (x + 1) pure ()` für ein Ausdruck? Und was macht
  ein `let` ohne `in`, wenn es nicht direkt in einem `do`-Block steht?
]

#hint[
  `let x = getLine` ist kein Fehler. Welchen Typ hat `x` dann? Was folgt daraus für `x + 1`?
]

#hint[
  `return (++)` hat den Typ `m (String -> String -> String)` für irgendeine Monade `m`. Hier wird es als Funktion
  benutzt, also ist `m` die Funktionsmonade `((->) r)`, und es gilt `return (++) = const (++)`. Was ergibt dann
  `return (++) <$> x <*> z`?
]

#sample[
  *Fehler*, in der Reihenfolge, in der GHC sie meldet:

  - Im `else`-Zweig steht `let z = getLine` ohne `in` und ohne `do`: ein Parse-Fehler. Die Zweige von `if` sind
    Ausdrücke, keine `do`-Blöcke. Mehrere Schritte brauchen ein eigenes `do`.
  - `getChar == 'y'` vergleicht die Aktion `getChar :: IO Char` mit einem `Char`. Erst muss das Zeichen mit
    `c <- getChar` gelesen werden.
  - Auch im `then`-Zweig fehlt das `do`: Die zwei Zeilen sind ein Ausdruck, `print` wird auf `(x + 1)`, `pure` und
    `()` angewendet.
  - `x` ist die Aktion `getLine :: IO String`, kein String und schon gar keine Zahl. Sie muss mit `s <- x` ausgeführt
    und das Ergebnis mit `read` in eine Zahl umgewandelt werden. Nur `x' <- x; print (x' + 1)` reicht nicht: Dann ist
    `x' :: String`, und es gibt kein `Num String`.
  - `return (++) <$> x <*> z` ist `fmap (const (++)) x <*> z :: IO (String -> String)`, und Funktionen lassen sich nicht
    mit `print` ausgeben. Gemeint ist `(++) <$> x <*> z`.

  *Korrekt, aber seltsam:* `let x = getLine` benennt nur die Aktion. Sie wird bei jedem `s <- x` neu ausgeführt, also
  ist das nur ein zweiter Name für `getLine`. `_ <- putStrLn ""` gibt eine leere Zeile aus. Das ist eine Wirkung, die
  bleibt, wenn man das Verhalten nicht ändern will, nur das `_ <-` ist überflüssig. `return 0` und `() <- putStr ""` tun
  nichts und können weg: `return` beendet nichts (siehe #xref("do-return")), und `putStr ""` gibt nichts aus.

  *Korrigiert*, mit `getLine` statt `getChar`, damit der Zeilenumbruch nach dem `y` nicht als nächste Eingabe übrig
  bleibt:

  ```haskell
  main :: IO ()
  main = do
    putStrLn ""
    c <- getLine
    if c == "y"
      then do
        s <- getLine
        print (read s + 1 :: Int)
      else do
        print =<< ((++) <$> getLine <*> getLine)
        main
  ```
]
