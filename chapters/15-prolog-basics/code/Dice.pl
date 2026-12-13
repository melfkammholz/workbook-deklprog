sum3(X, Y, Z, S) :- S is X + Y + Z.

#ifdef TEMPLATE
% Model a fair six-sided die and compute all throws of three dice that sum to 11.
#else
dice(X) :- member(X, [1, 2, 3, 4, 5, 6]).

eleven(X, Y, Z) :- dice(X), dice(Y), dice(Z), sum3(X, Y, Z, 11).
#endif
