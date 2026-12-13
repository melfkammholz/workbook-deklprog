% The SLD tree for the query below: leftmost selection, clauses in program order.
% app([],    L, L).                         (1)
% app([E|R], L, [E|RL]) :- app(R, L, RL).   (2)


?- app(X, Y, [1]).
#ifndef TEMPLATE
  | app([], L1, L1).
  | {X |-> [], Y |-> [1], L1 |-> [1]}
  ?- .                                         {X |-> [], Y |-> [1]}
  | app([E2|R2], L2, [E2|RL2]) :- app(R2, L2, RL2).
  | {X |-> [1|R2], Y |-> L2, E2 |-> 1, RL2 |-> []}
  ?- app(R2, L2, []).
    | app([], L3, L3).
    | {R2 |-> [], L2 |-> [], L3 |-> []}
    ?- .                                       {X |-> [1], Y |-> []}
#endif
