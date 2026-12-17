% Whether someone is related to themselves is left open in the exercise: both
% versions of the rules pass, with and without P1 \= P2.
others(Goal, P1, P2) :- call(Goal, P1, P2), P1 \== P2.

% The queries, written as facts anfrage(Query), are compared by their answers,
% not by how they are written.

% Some anfrage has exactly these answers for its variables, in any order of the variables.
anfrage_with_answers(Expected) :-
  user:anfrage(Query),
  term_variables(Query, Vars),
  Vars = [_|_],
  permutation(Vars, Ordered),
  catch(findall(Ordered, user:Query, Found), _, fail),
  sort(Found, Answers),
  sort(Expected, Answers).

% Some anfrage without variables is about these names and has this answer.
anfrage_with_answer(Names, Expected) :-
  user:anfrage(Query),
  ground(Query),
  forall(member(Name, Names), mentions(Query, Name)),
  catch((user:Query -> Answer = true ; Answer = false), _, fail),
  Answer == Expected.

mentions(Term, Term).
mentions(Term, Name) :- compound(Term), arg(_, Term, Arg), mentions(Arg, Name).

check("laeuftFuer: alle Personen und Teams", solutions(P-T, laeuftFuer(P, T),
      [herrmann-ger, voigt-ger, davidova-cze, samuelsson-swe, boe-nor, lien-nor, laegreid-nor])).
check("nimmtTeilAn: alle Personen und Wettkämpfe", solutions(P-W, nimmtTeilAn(P, W),
      [herrmann-sprint, voigt-verfolgungf, davidova-sprint, samuelsson-verfolgungm,
       boe-verfolgungm, lien-verfolgungf, laegreid-verfolgungm])).
check("laufenZusammen: gleiches Team",       holds(laufenZusammen(herrmann, voigt))).
check("laufenZusammen: auch umgekehrt",      holds(laufenZusammen(voigt, herrmann))).
check("laufenZusammen: gleicher Wettkampf genügt nicht", fails(laufenZusammen(herrmann, davidova))).
check("laufenZusammen: wer läuft mit Boe?",  solutions(P, others(laufenZusammen, boe, P), [lien, laegreid])).
check("laufenZusammen: alle Paare",          solutions(P-Q, others(laufenZusammen, P, Q),
      [herrmann-voigt, voigt-herrmann, boe-lien, lien-boe, boe-laegreid, laegreid-boe, lien-laegreid, laegreid-lien])).
check("konkurriertMit: Davidova und Herrmann", holds(konkurriertMit(davidova, herrmann))).
check("konkurriertMit: gleiches Team genügt nicht", fails(konkurriertMit(herrmann, voigt))).
check("konkurriertMit: wer konkurriert mit Lien?", solutions(P, others(konkurriertMit, P, lien), [voigt])).
check("konkurriertMit: alle Paare",          solutions(P-Q, others(konkurriertMit, P, Q),
      [herrmann-davidova, davidova-herrmann, voigt-lien, lien-voigt, samuelsson-boe, boe-samuelsson,
       samuelsson-laegreid, laegreid-samuelsson, boe-laegreid, laegreid-boe])).

check("Anfrage 1: Läuft Herrmann für Schweden?", holds(anfrage_with_answer([herrmann, swe], false))).
check("Anfrage 2: Nimmt Boe am Sprint teil?", holds(anfrage_with_answer([boe, sprint], false))).
check("Anfrage 3: Für welches Team läuft Laegreid?", holds(anfrage_with_answers([[nor]]))).
check("Anfrage 4: Wer läuft für Deutschland?", holds(anfrage_with_answers([[herrmann], [voigt]]))).
check("Anfrage 5: Personen und Teams",       holds(anfrage_with_answers(
      [[herrmann, ger], [voigt, ger], [davidova, cze], [samuelsson, swe], [boe, nor], [lien, nor], [laegreid, nor]]))).
check("Anfrage 6: Personen und Wettkämpfe",  holds(anfrage_with_answers(
      [[herrmann, sprint], [voigt, verfolgungf], [davidova, sprint], [samuelsson, verfolgungm],
       [boe, verfolgungm], [lien, verfolgungf], [laegreid, verfolgungm]]))).
check("Anfrage 7: Konkurriert Davidova mit Herrmann?", holds(anfrage_with_answer([davidova, herrmann], true))).
% Without P1 \= P2, Lien is an answer too.
check("Anfrage 8: Wer konkurriert mit Lien?", holds((anfrage_with_answers([[voigt]]) ; anfrage_with_answers([[voigt], [lien]])))).
