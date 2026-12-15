% The SLD tree for the query below: leftmost selection, clauses in program order.
% nth(o   , [E|_L], E).                   (1)
% nth(s(N), [_A|L], E) :- nth(N, L, E).   (2)


?- nth(X, [1, 2, 1], 1).
#ifndef TEMPLATE
  | nth(o, [E1|_L1], E1).
  | {X |-> o, E1 |-> 1, _L1 |-> [2, 1]}
  ?- .                                     {X |-> o}
  | nth(s(N2), [_A2|L2], E2) :- nth(N2, L2, E2).
  | {X |-> s(N2), _A2 |-> 1, L2 |-> [2, 1], E2 |-> 1}
  ?- nth(N2, [2, 1], 1).
    | nth(s(N3), [_A3|L3], E3) :- nth(N3, L3, E3).
    | {N2 |-> s(N3), _A3 |-> 2, L3 |-> [1], E3 |-> 1}
    ?- nth(N3, [1], 1).
      | nth(o, [E4|_L4], E4).
      | {N3 |-> o, E4 |-> 1, _L4 |-> []}
      ?- .                                 {X |-> s(s(o))}
      | nth(s(N5), [_A5|L5], E5) :- nth(N5, L5, E5).
      | {N3 |-> s(N5), _A5 |-> 1, L5 |-> [], E5 |-> 1}
      ?- nth(N5, [], 1).
        | no rule
#endif
