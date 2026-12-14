In dieser und der nächsten Aufgabe baust du ein Black-Jack-Spiel für die Kommandozeile. Die Karten und die Regeln
stellt das Modul `Cards` bereit, siehe #xref("black-jack"). Hier geht es zuerst um die Frage, die das Spiel immer
wieder stellt.

+ Implementiere `yesNoQuestion :: String -> IO Bool`. Die Funktion gibt die übergebene Ja-Nein-Frage aus, gefolgt von
  `(y)es | (n)o`, und liest die Antwort. Beginnt sie mit `y`, ist das Ergebnis `True`, beginnt sie mit `n`, ist es
  `False`. Bei jeder anderen Eingabe wird die Frage wiederholt, bis eine gültige Antwort kommt.
  ```
  ghci> yesNoQuestion "Draw another card?"
  Draw another card? (y)es | (n)o
  vielleicht
  Draw another card? (y)es | (n)o
  yes
  True
  ```
  Schreibe die Funktion mit der `do`-Notation.
+ Schreibe dieselbe Funktion als `yesNoQuestion'` noch einmal, diesmal ohne `do`, nur mit `(>>=)` und `(>>)`.
+ Warum ist `getLine` hier besser geeignet als `getChar`? Probiere es aus.

#hint[
  Die Wiederholung ist Rekursion: Bei einer ungültigen Antwort ist das Ergebnis einfach `yesNoQuestion question`.
]

#hint[
  Unterscheide die Antwort mit `case`. Das Muster `'y' : _` passt auf jeden String, der mit `y` beginnt.
]

#sample[
  Mit `getChar` wird nur das erste Zeichen gelesen. Der Zeilenumbruch, mit dem die Eingabe abgeschickt wurde, bleibt
  in der Eingabe und ist das Zeichen, das der nächste `getChar` liest. Das ist eine ungültige Antwort, und die nächste
  Frage erscheint zweimal. Außerdem hat `getChar` den Typ `IO Char`: Das Muster `'y' : _` passt dann nicht, sondern
  nur `'y'`.
]
