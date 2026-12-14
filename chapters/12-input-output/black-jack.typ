Jetzt wird gespielt. Implementiere `blackJack :: IO ()`, die den Spielablauf auf der Kommandozeile umsetzt:

- Ein neues Spiel beginnt mit einem gemischten Deck und einer leeren Hand.
- In jeder Runde werden die Hand und ihr Wert ausgegeben. Ist das Spiel vorbei (21 oder mehr), ist die Bank dran.
  Sonst wird gefragt, ob eine weitere Karte gezogen werden soll. Bei Ja wird gezogen und die nächste Runde beginnt,
  bei Nein ist die Bank dran.
- Die Bank zieht vom restlichen Deck. Ihre Hand, ihr Wert und der Gewinner werden ausgegeben, dann wird gefragt, ob
  noch ein Spiel gespielt werden soll.

So kann ein Spiel aussehen:

```
ghci> blackJack
Welcome to Black Jack!
Your current hand:
Your current score: 0
Draw another card? (y)es | (n)o
y
Your current hand: 🃊
Your current score: 10
Draw another card? (y)es | (n)o
y
Your current hand: 🃈 🃊
Your current score: 18
Draw another card? (y)es | (n)o
n
The bank's hand: 🃝 🂤 🂩
The bank's score: 23
The Guest won.
Play again? (y)es | (n)o
n
```

Die Tests spielen mit festen Eingaben und suchen in der Ausgabe nach den Zeilen aus diesem Beispiel. Übernimm die
Texte also genau (`Welcome to Black Jack!`, `Your current score: …`, `The bank's score: …`, `The … won.` und die
Fragen). Damit die Tests das Deck kennen, mische es mit `shuffle` aus `Cards`, einmal zu Beginn jedes Spiels.

Das Modul `Cards` stellt dafür bereit:

```haskell
type Deck = [Card]
type Hand = [Card]
data Player = Bank | Guest deriving Show

pretty   :: Pretty a => a -> String  -- Karten und Hände als Text
fullDeck :: Deck                     -- alle 52 Karten, sortiert
shuffle  :: Deck -> IO Deck          -- dieselben Karten, zufällig gemischt
draw     :: Deck -> Hand -> (Deck, Hand)  -- die oberste Karte auf die Hand
getValue :: Hand -> Int              -- der Wert einer Hand
gameOver :: Hand -> Bool             -- 21 oder mehr?
playBank :: Deck -> Hand             -- die Hand, die die Bank vom Deck zieht
winner   :: Hand -> Hand -> Player   -- Gewinner aus Gast- und Bankhand
```

Benutze dein `yesNoQuestion` aus #xref("yes-no-question").

#hint[
  Teile das Spiel in Hilfsfunktionen auf, etwa
  ```haskell
  newGame :: IO (Deck, Hand)        -- gemischtes Deck, leere Hand
  loop    :: (Deck, Hand) -> IO ()  -- eine Runde, dann rekursiv die nächste
  endGame :: (Deck, Hand) -> IO ()  -- die Bank spielt, dann „Play again?“
  ```
]

#hint[
  Den Zustand zwischen den Runden gibt es nur als Argument von `loop`. Nach dem Ziehen ist der neue Zustand
  `uncurry draw state`, und die nächste Runde ist `loop (uncurry draw state)`.
]

#hint[
  „Noch ein Spiel“ ist einfach ein weiterer Aufruf von `blackJack`, und „kein Spiel mehr“ ist `return ()`.
]

#draft-note[Das Modul `Cards` ist nachgebaut (Typen und Namen wie auf den Folien von Woche 7), nicht der Code aus
Übungsserie 2. Auf den Folien ist `fullDeck` eine Aktion (`shuffle <$> fullDeck`), hier ist `shuffle` die Aktion.]
