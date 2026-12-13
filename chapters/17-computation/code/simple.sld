% The SLD tree for the query below: leftmost selection, clauses in program order.
% p(a).                  (1)
% p(b).                  (2)
% q(b).                  (3)
% r(X) :- p(X), q(X).    (4)


?- r(Y).
#ifndef TEMPLATE
  | r(X1) :- p(X1), q(X1).
  | {Y |-> X1}
  ?- p(X1), q(X1).
    | p(a).
    | {X1 |-> a}
    ?- q(a).
      | no rule
    | p(b).
    | {X1 |-> b}
    ?- q(b).
      | q(b).
      | {}
      ?- .                     {Y |-> b}
#endif
