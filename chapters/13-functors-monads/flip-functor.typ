Die `Functor`-Instanz für `Either e` verändert nur Werte in einem `Right`:

```haskell
fmap length (Right "Mahalo") = Right 6
fmap length (Left "Fehler")  = Left "Fehler"
```

Wie bekommen wir ein `fmap`, das stattdessen auf `Left` wirkt? Wir könnten einen eigenen Datentyp definieren, bei dem
die Typparameter von `Either` vertauscht sind. Hier gehen wir einen anderen Weg, der `Either` wiederverwendet und auch
für andere Typen funktioniert.

+ Warum wirkt `fmap` bei `Either` nur auf `Right`? Welchen Typparameter müsste man festhalten, damit es auf `Left`
  wirkt, und warum lässt sich dafür nicht direkt eine Instanz angeben?
+ Die Typkonstruktorklasse `Bifunctor` (siehe #xref("bifunctor")) erlaubt es, beide Typparameter abzubilden:
  ```haskell
  class Bifunctor p where
    bimap :: (a -> b) -> (c -> d) -> p a c -> p b d
  ```
  Gib Instanzen für `Either` und `(,)` an.
+ Definiere mit `bimap` die Funktionen `first` und `second`, die nur den ersten bzw. nur den zweiten Typparameter
  abbilden. Welcher bekannten Funktion entspricht `second` bei `Either` und `(,)`?
+ Die Funktion `flip` vertauscht die Argumente einer Funktion. Der folgende Typ macht dasselbe mit den Parametern
  eines Typkonstruktors `p`:
  ```haskell
  newtype Flip p a b = Flip (p b a)
  ```
  Welchen Typ hat `Flip (Left "Fehler")`? Welchen kind haben `Flip Either` und `Flip Either a`?
+ Gib eine `Functor`-Instanz für `Flip p a` an. Was muss `p` dafür können? Was ergibt jetzt
  `fmap length (Flip (Left "Fehler"))`?
+ Auch `Flip p` hat wieder zwei Typparameter. Gib eine `Bifunctor`-Instanz dafür an.
+ `first length (Left "Fehler")` verändert das `Left` auch ohne `Flip`. Wann brauchen wir `Flip` trotzdem?

#hint[
  Welchen kind erwartet `Functor` (siehe #xref("functor-kind"))? Typkonstruktoren lassen sich wie Funktionen partiell
  applizieren. Welcher Parameter wird dabei zuerst festgelegt?
]

#hint[
  Bei `first` soll der zweite Typparameter unverändert bleiben. Welche Funktion verändert ihr Argument nicht?
]

#hint[
  Schreibe für die `Functor`-Instanz den Typ von `fmap` auf und setze `Flip p a` für `f` ein:
  ```haskell
  fmap :: (b -> c) -> Flip p a b -> Flip p a c
  ```
  In `Flip x :: Flip p a b` hat `x` den Typ `p b a`. Gesucht ist ein Wert vom Typ `p c a`. An welcher Stelle steht der
  Parameter, der sich ändert?
]

#hint[
  Für die `Bifunctor`-Instanz von `Flip p` hilft derselbe Trick: Welchen Typ hat der Wert im `Flip` vorher, welchen
  nachher? In welcher Reihenfolge braucht das `bimap` von `p` dann die beiden Funktionen?
]

#sample[
  + `Functor` erwartet einen Typkonstruktor mit kind `Type -> Type`, `Either` hat aber den kind
    `Type -> Type -> Type`. Die partielle Applikation `Either e` legt den ersten Parameter fest, also den Typ in `Left`.
    Für `fmap` bleibt nur der zweite. Damit `fmap` auf `Left` wirkt, müsste man den _zweiten_ Parameter festhalten und
    den ersten offen lassen. Bei Funktionen ginge das mit einem Lambda oder mit `flip`, für Typen hat Haskell kein
    Lambda.
  + `bimap` wendet auf jeden Wert die Funktion an, die zu seinem Typparameter gehört. Bei `Either` ist immer nur einer
    der Werte da, bei `(,)` sind es beide. Die Instanzen stehen im Code.
  + Der jeweils andere Parameter wird mit `id` abgebildet, bleibt also, wie er ist: `first f = bimap f id` und
    `second g = bimap id g`. Bei `Either` und `(,)` ist `second` genau `fmap`.
  + Aus `Left "Fehler" :: Either String a` wird `Flip (Left "Fehler") :: Flip Either a String`. Der Wert ist derselbe,
    nur die Parameter stehen im Typ andersherum. `Flip Either` hat wie `Either` den kind `Type -> Type -> Type`,
    `Flip Either a` hat den kind `Type -> Type` und passt damit zu `Functor`.
  + Der letzte Parameter von `Flip p a b` ist der _erste_ von `p b a`. `fmap` für `Flip p a` ist also `first` für `p`,
    und dafür muss `p` ein `Bifunctor` sein:
    ```haskell
    instance Bifunctor p => Functor (Flip p a) where
      fmap f (Flip x) = Flip (first f x)
    ```
    Das gesuchte `fmap` auf `Left` ist damit
    ```haskell
      fmap length (Flip (Left "Fehler"))
    = Flip (first length (Left "Fehler"))
    = Flip (bimap length id (Left "Fehler"))
    = Flip (Left 6)
    ```
    Ein `Right` bleibt jetzt unverändert: `fmap length (Flip (Right "Mahalo")) = Flip (Right "Mahalo")`.
  + Weil die Typparameter vertauscht sind, müssen auch die beiden Funktionen vertauscht werden:
    `bimap f g (Flip x) = Flip (bimap g f x)`.
  + Wollen wir nur ein `Left` verändern, reicht `first`. `Flip` brauchen wir, wenn eine Funktion einen `Functor`
    verlangt, zum Beispiel `(<$) :: Functor f => a -> f b -> f a`:
    ```haskell
    0 <$ Flip (Left "Fehler") = Flip (Left 0)
    ```
    Solche Funktionen können nur den letzten Typparameter verändern. `Flip` macht den ersten zum letzten.
]

#remark[
  Die Klasse `Bifunctor` mit `bimap`, `first` und `second` gibt es schon im Modul `Data.Bifunctor` der
  Standardbibliothek. `Flip` steht im Modul `Data.Bifunctor.Flip` des Pakets `bifunctors`, mit denselben Instanzen wie
  hier.
]
