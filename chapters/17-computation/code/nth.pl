nth(o   , [E|_L], E).
nth(s(N), [_A|L], E) :- nth(N, L, E).
