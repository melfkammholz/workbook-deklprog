Haskell-Funktionen sind rein (engl. pure): Bei gleichen Argumenten liefern sie
dasselbe Ergebnis und haben keine Seiteneffekte. Ein Programm muss aber
Eingaben lesen, Dateien schreiben und Text ausgeben. Diese Seiteneffekte
kapselt der Typ `IO`.

= Aktionen, die die Welt verändern

Stell dir einen Zustand vor, die _Welt_: alles außerhalb des Programms, also
Tastatur, Bildschirm und Dateien. Eine I/O-Aktion verändert die Welt Schritt
für Schritt, etwa indem sie eine Zeile liest oder Text ausgibt.

Ein Wert vom Typ `IO a` ist die _Beschreibung_ einer solchen Aktion, die beim Ausführen ein Ergebnis vom Typ `a`
liefert. `getLine :: IO String` liest eine Zeile und liefert sie, `putStrLn "Hallo" :: IO ()` gibt etwas aus und liefert
nur `()`. Jede Berechnung, die einen Seiteneffekt haben könnte, hat einen `IO`-Typ.

Ausgeführt wird eine Aktion erst, wenn sie Teil von `main` ist. `main :: IO ()` ist der Einstiegspunkt jedes
Haskell-Programms. (In GHCi und im Editor hier wird außerdem jede Aktion ausgeführt, die du eingibst.)

= Aktionen hintereinander

Meist folgen viele Aktionen aufeinander. Dafür gibt es die `do`-Notation:

```haskell
main :: IO ()
main = do
  putStrLn "Wie heißt du?"
  name <- getLine
  putStrLn ("Hallo, " ++ name ++ "!")
```

- Ein Wert vom Typ `a`, der in einer Aktion `IO a` steckt, lässt sich nur innerhalb eines `do`-Blocks mit `<-`
  herausholen. Hier ist `name :: String`.
- Ein `do`-Block für `IO` hat selbst einen Typ `IO …`. Darum kommt der Wert nie aus `IO` heraus: Wer ihn benutzt, ist
  selbst eine Aktion.
- Reine Funktionen kannst du überall benutzen, auch in einem `do`-Block. Brauchst du ihr Ergebnis als Aktion, etwa als
  letzten Schritt, macht `return` daraus eine: `return (length name) :: IO Int`.

#quiz(
  [Warum ist `length getLine` ein Typfehler?],
  choice(correct: true)[`getLine` ist eine Aktion `IO String`, kein `String`][Genau. Die Zeile gibt es erst, wenn die
    Aktion ausgeführt wird. Richtig ist `length <$> getLine :: IO Int` oder `s <- getLine` in einem `do`-Block.],
  choice[`length` funktioniert nur auf Listen von Zahlen][`length` funktioniert auf jeder Liste, also auch auf
    `String`.],
  choice[`getLine` braucht ein Argument][`getLine` hat kein Argument. Es ist selbst schon eine Aktion.],
)

= Die wichtigsten I/O-Funktionen

#table(
  columns: 2,
  table.header([Funktion], [Was sie tut]),
  [`getChar :: IO Char`], [liest ein Zeichen von der Standardeingabe],
  [`getLine :: IO String`], [liest eine Zeile von der Standardeingabe (ohne den Zeilenumbruch)],
  [`putStr :: String -> IO ()`], [schreibt einen String auf die Standardausgabe],
  [`putStrLn :: String -> IO ()`], [ebenso, mit Zeilenumbruch am Ende],
  [`print :: Show a => a -> IO ()`], [schreibt `show x` und einen Zeilenumbruch],
  [`readFile :: FilePath -> IO String`], [liest den Inhalt einer Datei],
  [`writeFile :: FilePath -> String -> IO ()`], [schreibt einen String in eine Datei],
)

Einen Wert von der Standardeingabe liest `read <$> getLine :: Read a => IO a`. Ist die Eingabe kein gültiger Wert,
bricht `read` das Programm ab. Sicherer sind `readMaybe` und `readEither` aus dem Modul `Text.Read`:

```haskell
import Text.Read (readMaybe)

readMaybe "42" :: Maybe Int    -- Just 42
readMaybe "4x2" :: Maybe Int   -- Nothing
```

#quiz(
  [Welchen Typ hat `readMaybe <$> getLine`, wenn eine `Int` gelesen werden soll?],
  choice[`Maybe Int`][`getLine` ist eine Aktion, also ist auch das Ergebnis von `<$>` eine.],
  choice[`Maybe (IO Int)`][`fmap` lässt die äußere Struktur stehen: Außen bleibt `IO`.],
  choice(correct: true)[`IO (Maybe Int)`][Genau. Die Aktion liest eine Zeile und liefert `Nothing`, wenn sie keine
    Zahl ist.],
)
