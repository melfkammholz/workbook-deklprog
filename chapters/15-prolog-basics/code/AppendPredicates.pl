not_member(X, L) :- \+ member(X, L).

% head(L, X): X is the first element of L.
#ifndef TEMPLATE
head(L, X) :- append([X], _, L).
#endif

% tail(L, T): T is L without its first element.
#ifndef TEMPLATE
tail(L, T) :- append([_], T, L).
#endif

% last(L, X): X is the last element of L.
#ifndef TEMPLATE
last(L, X) :- append(_, [X], L).
#endif

% member(X, L): X is an element of L.
#ifndef TEMPLATE
member(X, L) :- append(_, [X|_], L).
#endif

% dups(L, X): X occurs exactly twice in L.
#ifndef TEMPLATE
dups(L, X) :-
  append(Xs, [X|Rest], L),
  append(Ys, [X|Zs], Rest),
  not_member(X, Xs),
  not_member(X, Ys),
  not_member(X, Zs).
#endif

% sublist(Xs, Ys): Ys contains Xs without gaps.
#ifndef TEMPLATE
sublist(Xs, Ys) :- append(_, Zs, Ys), append(Xs, _, Zs).
#endif
