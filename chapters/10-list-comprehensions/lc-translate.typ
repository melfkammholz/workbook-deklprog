Übersetze die gegebenen Funktionen in eine äquivalente Funktion, die keine
list comprehensions verwendet. Im Editor stehen sie als `f1LC` bis `f6LC`;
schreibe deine Übersetzungen als `f1` bis `f6`.
- `f xs = [x * 2 | x <- xs, x > 0]`
- `f xs ys = [x + y | x <- xs, y <- ys]`
- `f xs ys = [(x, y) | x <- xs, y <- ys, x < y]`
- `f xss = [x | xs <- xss, length xs > 2, x <- xs, even x]`
- `f xs = [(x, y) | x <- xs, y <- [1..x], even (x + y)]`
- ```hs f xs = [(x, y) | x <- xs, let y = x * x, y `mod` 3 == 0]```
Sobald du die Listenmonade kennst, kannst du diese Aufgabe auch mit ihr lösen.
