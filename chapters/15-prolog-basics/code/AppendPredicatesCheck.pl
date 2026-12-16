% All solutions, sorted and without duplicates.
all(X, Goal, Xs) :- findall(X, Goal, Ys), sort(Ys, Xs).

% SWI-Prolog brings its own member/2 and last/2, which must not pass as the student's.
defined_by_you(Name/Arity) :-
  functor(Head, Name, Arity),
  predicate_property(user:Head, defined),
  \+ predicate_property(user:Head, imported_from(_)).

check("head: das erste Element",          solutions(X, head([1, 2, 3], X), [1])).
check("head: nicht für die leere Liste",  fails(head([], _))).
check("tail: der Rest",                   solutions(T, tail([1, 2, 3], T), [[2, 3]])).
check("tail: bei einem Element",          solutions(T, tail([1], T), [[]])).
check("tail: nicht für die leere Liste",  fails(tail([], _))).
check("last: selbst definiert",           holds(defined_by_you(last/2))).
check("last: das letzte Element",         solutions(X, last([1, 2, 3], X), [3])).
check("last: nicht für die leere Liste",  fails(last([], _))).
check("member: selbst definiert",         holds(defined_by_you(member/2))).
check("member: findet alle Elemente",     equals(Xs, all(X, member(X, [a, b, c]), Xs), [a, b, c])).
check("member: kein Element",             fails(member(d, [a, b, c]))).
check("dups: genau zweimal",              equals(Xs, all(X, dups([1, 2, 1, 3, 2, 2], X), Xs), [1])).
check("dups: mehrere Elemente",           equals(Xs, all(X, dups([a, b, b, a, c], X), Xs), [a, b])).
check("dups: direkt hintereinander",      equals(Xs, all(X, dups([a, a], X), Xs), [a])).
check("dups: keine Duplikate",            fails(dups([1, 2, 3], _))).
check("sublist: in der Mitte",            holds(sublist([2, 3], [1, 2, 3, 4]))).
check("sublist: die leere Liste",         holds(sublist([], [1, 2]))).
check("sublist: nicht mit Lücken",        fails(sublist([1, 3], [1, 2, 3]))).
check("sublist: nicht in anderer Reihenfolge", fails(sublist([2, 1], [1, 2, 3]))).
check("sublist: alle Teillisten",         equals(Xs, all(X, sublist(X, [1, 2, 3]), Xs),
      [[], [1], [1, 2], [1, 2, 3], [2], [2, 3], [3]])).
