# workbook-deklprog

Übungen zur Vorlesung „Deklarative Programmierung“ an der Christian-Albrechts-Universität zu Kiel, zum Bearbeiten im
[Workbook](https://github.com/melfkammholz/workbook).

Der Kurs folgt der Vorlesung: zuerst funktionale Programmierung in Haskell, dann logische Programmierung in Prolog.
Dazu kommen die Präsenzaufgaben aus den Übungen, nach Wochen sortiert. Zu jedem Kapitel gibt es Aufgaben mit Tests,
Hinweise, Musterlösungen und eine Selbstevaluation. Einige Abenteuer führen durch mehrere Aufgaben hintereinander.
Manche Verweise (Skript, Fachschaft, Moodle, Mattermost) beziehen sich auf die Veranstaltung in Kiel.

Dieses Workbook basiert auf [DeklProgSelftests](https://github.com/Ziharrk/DeklprogSelfTests) und ist deren Weiterentwicklung.

## Loslegen

Öffne <https://melfkammholz.github.io/workbook-deklprog/>. Das Workbook läuft ganz im Browser: Haskell und Prolog
werden dort ausgeführt, nichts muss installiert werden. Nach dem ersten Besuch geht es auch offline, und es lässt sich
als App installieren.

Deine Arbeit speichert der Browser. Auf der Startseite kannst du sie in eine Datei sichern und auf einem anderen Gerät oder
in einem anderen Browser wieder laden. Wenn es neue Aufgaben gibt, zeigt das Workbook das an; deine bisherige Arbeit
bleibt dabei erhalten.

## Fehler gefunden?

Lege hier ein [Issue](https://github.com/melfkammholz/workbook-deklprog/issues/new) an und nenne die Aufgabe (Titel
oder die Kennung aus der Adresse, etwa `#/item/binary-exponentiation`).

## Für Autorinnen und Autoren

Das Format beschreiben [format/chapter-yml.md](https://github.com/melfkammholz/workbook/blob/main/format/chapter-yml.md)
und [format/typst.md](https://github.com/melfkammholz/workbook/blob/main/format/typst.md) im Workbook. Aus dem Ordner
des Workbooks (Node ≥ 24, nach `npm install`; das GHC-Image wie in seinem README):

```sh
node src/build/cli.ts dev <kurs>      # Vorschau, baut bei jeder Änderung neu
node src/build/cli.ts build <kurs>    # prüft den Kurs (auch die SLD-Bäume) und baut ihn nach <kurs>/dist
node test/e2e-solutions.mjs <kurs>/dist .runtime/screenshots 01-expressions-functions …
                                      # jede Aufgabe mit Tests: Vorlage scheitert, Lösung besteht
```

Jeder Push auf `main` baut den Kurs neu und veröffentlicht ihn auf GitHub Pages (`.github/workflows/pages.yml`).
