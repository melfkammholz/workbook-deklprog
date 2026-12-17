% No warnings about variables that occur only once: in a query that is normal.
:- style_check(-singleton).

#ifdef TEMPLATE
% Facts: laeuftFuer/2 and nimmtTeilAn/2


% Rules: laufenZusammen/2 and konkurriertMit/2


% Queries: one anfrage/1 fact for each question

#else
laeuftFuer(herrmann,   ger).
laeuftFuer(voigt,      ger).
laeuftFuer(davidova,   cze).
laeuftFuer(samuelsson, swe).
laeuftFuer(boe,        nor).
laeuftFuer(lien,       nor).
laeuftFuer(laegreid,   nor).

nimmtTeilAn(herrmann,   sprint).
nimmtTeilAn(voigt,      verfolgungf).
nimmtTeilAn(davidova,   sprint).
nimmtTeilAn(samuelsson, verfolgungm).
nimmtTeilAn(boe,        verfolgungm).
nimmtTeilAn(lien,       verfolgungf).
nimmtTeilAn(laegreid,   verfolgungm).

laufenZusammen(P1, P2) :- laeuftFuer(P1, T), laeuftFuer(P2, T).

konkurriertMit(P1, P2) :- nimmtTeilAn(P1, W), nimmtTeilAn(P2, W).

anfrage(laeuftFuer(herrmann, swe)).
anfrage(nimmtTeilAn(boe, sprint)).
anfrage(laeuftFuer(laegreid, T)).
anfrage(laeuftFuer(P, ger)).
anfrage(laeuftFuer(P, T)).
anfrage(nimmtTeilAn(P, W)).
anfrage(konkurriertMit(davidova, herrmann)).
anfrage(konkurriertMit(P, lien)).
#endif
