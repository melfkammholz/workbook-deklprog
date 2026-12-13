% The SLD tree for the query below: leftmost selection, clauses in program order.
% q(1).                     (1)
% q(2).                     (2)
% r(2).                     (3)
% p(X) :- q(X), !, r(X).    (4)
% p(3).                     (5)


?- p(Y).
#ifndef TEMPLATE
  | p(X1) :- q(X1), !, r(X1).
  | {Y |-> X1}
  ?- q(X1), !, r(X1).
    | q(1).
    | {X1 |-> 1}
    ?- !, r(1).                @c
      | !
      ?- r(1).
        | no rule
    | pruned q/1 #2            by @c
  | pruned p/1 #2              by @c
#endif
