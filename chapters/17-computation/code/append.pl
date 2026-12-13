app([],    L, L).
app([E|R], L, [E|RL]) :- app(R, L, RL).
