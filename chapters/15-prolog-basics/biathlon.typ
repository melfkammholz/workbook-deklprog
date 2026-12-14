Gib Fakten für die Beziehungen zwischen Biathletinnen und Biathleten,
Wettkämpfen und Teams an. Verwende dabei die Atome

- `nor`, `ger`, `swe`, `cze` für die Teams,
- `verfolgungf`, `sprint`, `verfolgungm` für die Wettkämpfe,
- `lien`, `davidova`, `herrmann`, `samuelsson`, `boe`, `voigt`, `laegreid` für
  die Personen,

und definiere die Relationen `laeuftFuer(Person, Team)` und
`nimmtTeilAn(Person, Wettkampf)` durch entsprechende Klauseln. Alle benötigten
Informationen stehen in der folgenden Tabelle.

#align(center, table(
  columns: 3,
  align: left,
  table.header([Person], [Team], [Wettkampf]),
  [Herrmann],   [GER], [Sprint],
  [Voigt],      [GER], [Verfolgung Frauen],
  [Davidova],   [CZE], [Sprint],
  [Samuelsson], [SWE], [Verfolgung Männer],
  [Boe],        [NOR], [Verfolgung Männer],
  [Lien],       [NOR], [Verfolgung Frauen],
  [Laegreid],   [NOR], [Verfolgung Männer],
))

Definiere damit die zwei Relationen `laufenZusammen(Person1, Person2)` und
`konkurriertMit(Person1, Person2)`. Dabei bezieht sich `laufenZusammen` auf die
Teamzugehörigkeit und `konkurriertMit` auf Personen, die im selben Wettkampf
antreten.

Formuliere mit den Relationen folgende Anfragen in Prolog und probiere sie aus:

+ Läuft Herrmann für Schweden?
+ Nimmt Boe am Sprint teil?
+ Für welches Team läuft Laegreid?
+ Welche Personen laufen für Deutschland?
+ Welche Personen in welchen Teams sind bekannt?
+ Welche Personen bei welchen Wettkämpfen sind bekannt?
+ Konkurriert Davidova mit Herrmann?
+ Wer konkurriert mit Lien?

#hint[Zwei Personen laufen zusammen, wenn es ein Team gibt, für das beide laufen.
Im Rumpf einer Regel darf eine Variable vorkommen, die im Kopf nicht vorkommt.]

#sample[
  ```prolog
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
  ```
  Die Anfragen:
  ```prolog
  ?- laeuftFuer(herrmann, swe).
  false.

  ?- nimmtTeilAn(boe, sprint).
  false.

  ?- laeuftFuer(laegreid, T).
  T = nor.

  ?- laeuftFuer(P, ger).
  P = herrmann ;
  P = voigt.

  ?- laeuftFuer(P, T).
  P = herrmann, T = ger ;
  P = voigt, T = ger ;
  ...

  ?- nimmtTeilAn(P, W).
  P = herrmann, W = sprint ;
  P = voigt, W = verfolgungf ;
  ...

  ?- konkurriertMit(davidova, herrmann).
  true.

  ?- konkurriertMit(P, lien).
  P = voigt ;
  P = lien ;
  false.
  ```
  Mit diesen Regeln läuft jede Person mit sich selbst zusammen und konkurriert
  mit sich selbst. Wer das ausschließen will, ergänzt im Rumpf `P1 \= P2`:
  ```prolog
  laufenZusammen(P1, P2) :- laeuftFuer(P1, T), laeuftFuer(P2, T), P1 \= P2.

  konkurriertMit(P1, P2) :- nimmtTeilAn(P1, W), nimmtTeilAn(P2, W), P1 \= P2.
  ```
  Dann antwortet `?- konkurriertMit(P, lien).` nur noch mit `P = voigt`.
]
