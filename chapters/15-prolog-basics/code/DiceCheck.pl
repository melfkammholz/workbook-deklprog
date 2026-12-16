check("dice: sechs Seiten",               solutions(X, dice(X), [1, 2, 3, 4, 5, 6])).
check("eleven: ein Wurf mit Summe 11",    holds(eleven(6, 4, 1))).
check("eleven: ein Wurf mit Summe 12",    fails(eleven(6, 4, 2))).
check("eleven: nur Augenzahlen bis 6",    fails(eleven(7, 3, 1))).
check("eleven: alle 27 Würfe",            equals(N, (findall((X, Y, Z), eleven(X, Y, Z), Ws), length(Ws, N)), 27)).
