Eine Funktion `g :: a -> b` wenden wir auf einen Wert `x :: a` an, indem wir 
`g x` oder `g $ x` schreiben. Oft steckt der Wert aber in einer Struktur: in 
einer Liste (`[a]`), in einem `Maybe a`, in einem `IO a`. Wie wenden wir `g` 
dann an? Dafür gibt es `fmap`.

```haskell
class Functor f where
  fmap :: (a -> b) -> f a -> f b
```

`Functor` ist eine #emph[Typkonstruktorklasse]: `f` steht nicht für einen Typ
wie `Int`, sondern für einen Typkonstruktor wie `Maybe`, `[]` oder `IO`, der
erst mit einem Argument zu einem Typ wird.

Wir können für `f` ebenso einen Typen auf Typebene angeben. Diese Typen 
werden #emph[kinds] genannt. `f` hat den kind `Type -> Type`. Die 
Typkonstruktorklasse kann alternativ so angegeben werden.

```haskell
class Functor (f :: Type -> Type) where
  fmap :: (a -> b) -> f a -> f b
```

Wenn wir nun `f` mit den Typen `a` und `b` applizieren, sehen wir, dass sich
bei `f a` und `f b` um Typen handelt, da sie den kind `Type` haben.

= Zwei Sichtweisen

#tabs(
  label: "Sichtweise",
  tab("Auf alle Werte anwenden")[
    `fmap g` wendet `g` auf alle Werte vom Typ `a` an, die in der Struktur stecken, und macht aus ihnen Werte vom Typ
    `b`. Die Struktur selbst bleibt, wie sie ist.

    ```haskell
    fmap even [1, 2, 3, 4]   -- [False, True, False, True]
    fmap negate (Just 1)     -- Just (-1)
    fmap negate Nothing      -- Nothing
    fmap succ (Left ())      -- Left (): in Left steckt kein Wert vom Typ b
    fmap length getLine      -- eine IO Int: die Länge der eingegebenen Zeile
    ```
  ],
  tab("Funktionen umbauen")[
    Mit Klammern geschrieben ist der Typ `fmap :: (a -> b) -> (f a -> f b)`. `fmap` nimmt also eine Funktion auf
    gewöhnlichen Werten und macht daraus eine Funktion auf Strukturen.

    ```haskell
         negate :: Num a              =>       a ->       a
    fmap negate :: (Functor f, Num a) => f     a -> f     a
    -- für einen bestimmten Funktor, hier Maybe:
    fmap negate :: Num a              => Maybe a -> Maybe a
    ```
  ],
)

Beide Sichtweisen beschreiben dieselbe Funktion. Die erste passt, wenn du an einen konkreten Wert denkst, die zweite,
wenn du Funktionen zusammensetzt.

#quiz(
  [Was ergibt `fmap (* 2) (Just 3)`?],
  choice(correct: true)[`Just 6`][Genau. Die Funktion wird auf den Wert im `Just` angewendet, das `Just` bleibt.],
  choice[`6`][Das Ergebnis von `fmap` steckt wieder in derselben Struktur: Der Typ ist `Maybe Int`, nicht `Int`.],
  choice[`Just (* 2) 3`][Das ist kein gültiger Ausdruck: `Just` nimmt genau ein Argument.],
)

= `fmap` als Funktionsanwendung

`fmap` lässt sich mit dem Operator `(<$>)` infix schreiben. Der Name erinnert an `($)`, die gewöhnliche
Funktionsanwendung, und das ist Absicht:

```haskell
negate  $           1      -- negate      ::          Int ->          Int
negate <$> Identity 1      -- fmap negate :: Identity Int -> Identity Int
negate <$>     Just 1      -- fmap negate :: Maybe    Int -> Maybe    Int
negate <$>    [1, -2]      -- fmap negate :: [Int]        -> [Int]
```

`fmap` verallgemeinert die Funktionsanwendung auf Werte, die in Strukturen stecken. `Identity` aus
`Data.Functor.Identity` ist dabei die Struktur, die gar nichts hinzufügt: Dort ist `<$>` genau dasselbe wie `$`.

#quiz(
  [Welchen Typ hat `length <$> getLine`?],
  choice[`Int`][`getLine` ist eine Aktion, kein String. Das Ergebnis von `<$>` steckt wieder in `IO`.],
  choice(correct: true)[`IO Int`][Genau. Beim Ausführen liest die Aktion eine Zeile und liefert deren Länge.],
  choice[`IO String -> IO Int`][Das ist der Typ von `fmap length` für `IO`. Mit `getLine` als Argument bleibt
    `IO Int` übrig.],
)

Was `fmap` nicht kann:
- Eine Funktion mit _zwei_ Argumenten auf zwei Werte in Strukturen anwenden. 
  Dafür gibt es Applicatives, siehe #xref("applicative-anwendung").
- Die Funktion kann die Struktur nicht ändern, indem sie z.B. Konstruktoren
  tauscht. Das können Monaden.
