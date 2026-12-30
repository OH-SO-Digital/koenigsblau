---
station: verify
status: ready
track: full
feature: paraphe
audience: tech
---

# Prüfung von Königsblau 2.3, Build 48

Am 30. Dezember 2026 lokal auf macOS mit Apple Silicon und privater Konfiguration geprüft. Alle Beispiele stammen aus künstlich gezeichneten Vektorpfaden. Die Prüfungen öffnen keine privaten Dokumente.

## Beobachtete Läufe

- Vor der Änderung bestand Build 45 die vorhandenen Tests. Danach schlugen die neuen Prüfungen für die Projektadresse, die Karte, das Profil und den Schalter im bisherigen Stand fehl.
- Beim ersten Test mit zwei Pfaden im selben PDF-Inhaltsstrom beeinflusste die erste Änderung die zweite Prüfung. Eine getrennte Kopie je Bearbeitung behebt das.
- Tests für verdeckte Formen wiesen zunächst eine fälschlich akzeptierte Karte nach. Ein sehr spitzes Strichende löste danach eine falsche Ablehnung aus. Die korrigierte Prüfung toleriert die Abweichung beim Rendern und weist die drei Testbeschnitte ab.
- `bash scripts/build.sh && bash scripts/test.sh` mit `PUBLIC_UPDATES=0` im selben Arbeitsverzeichnis bestanden. Die synthetische Zwischenablage meldet wie im Ausgangsstand dreimal eine fehlende Sandbox-Erweiterung. Die Prüfung der Reihenfolge und der akzeptierten Dateitypen bestand.

## Kriterien

| Kennung | Prüfung und Ergebnis |
|---|---|
| AC-20 | `tests/distribution.py` kontrolliert beide Impressen, NOTICE und den Link im Lizenzordner. AppKit meldet die richtige URL als anklickbaren Text in beiden Sprachen. |
| AC-21 | Beide Sprachen und beide Darstellungen mit grauem und aktiviertem Feld. Die Einrichtung beginnt ohne Kürzel. |
| AC-22 | Beide Stempel in umgekehrter Reihenfolge und mit eigener Position. Ablehnung bei falscher Zahl, Duplikat, falschem Feld, Überstand und deutlichem Beschnitt. Änderung der Karte vor Bestätigung abgewiesen, ursprüngliche Fassung erneut geprüft. |
| AC-23 | Ältere Profile dekodiert. Signierter Test in der App Sandbox mit zwei zufällig benannten Testeinträgen. Hinzufügen und Entfernen des Kürzels erhält Bild und Vergleichswerte der Hauptunterschrift sowie den Nachbareintrag. |
| AC-24 | Je Tinte drei Dokumente. Unterschrift allein, Kürzel allein, beide zusammen und wiederholte Kürzel auf weiteren Seiten. Pfade, Farbwerte, Positionen, Fremdzeichen, Seitenliste und unveränderte Originale verglichen. |
| AC-25 | Separater AppKit-Lauf in Deutsch und Englisch, hell und dunkel. Hauptansicht mit und ohne Kürzel, alle drei Farben, Abbruch, Löschung, erneutes Ergänzen und veränderte Datei geprüft. |

## Messung und Grenzen

Je Tinte 2 von 2 Zielvarianten korrekt eingefärbt, Kürzel alleine und beide Zeichen im selben Dokument. Der lokale AppKit-Lauf verwendet einen Testspeicher und simuliert die Zustimmung. Der Schlüsselbundtest läuft separat und schreibt ausschließlich temporäre Testeinträge. Keine manuellen Unterschriften über Kamera oder Trackpad verifiziert. Die Erkennung ist für die unveränderte Karte mit schwarzen Vektorzeichen aus Apple Vorschau ausgelegt. Eine teilweise verdeckte Form kann bei sehr kleinen Abweichungen die Toleranz unterschreiten. Das Bestätigungsfenster zeigt daher die vollständigen Konturen.

## Ergänzungen in Build 48

- AC-8. Leere Einstellungen ergeben Königsblau. Alle drei Werte aus früheren Versionen bleiben lesbar. Alle drei Menüaktionen ergeben nach erneutem Öffnen den gewählten Wert. Ungültige Werte fallen auf Königsblau zurück. Isolierte Einstellungen, Deutsch und Englisch.
- AC-24. Vorhandene schwarze Zeichen werden auch bei ausgeschaltetem Schalter eingefärbt. Die Tests vergleichen die Positionen neuer Abdrücke bei 0, 90, 180 und 270 Grad und verschobenem sichtbarem Seitenbereich. Das Beispiel enthält geteilte Seiteninhalte, ein geerbtes Signaturfeld und fremde Formen. Mehrfach verwendete schwarze Pfade, gedruckte Unterschriftszeilen und zusammengeführte Inhaltsströme haben eigene Prüfungen.
- AC-25. Ein isolierter AppKit-Lauf mit künstlichen Zeichen zeigt drei Seiten. Eine enthält ein neu gesetztes Kürzel, eine ein eingefärbtes Kürzel und eine eine eingefärbte Hauptunterschrift. Je zwei Sprachfassungen und Erscheinungsbilder geprüft.
- Die lokale Testsuite für den privaten Build einschließlich der erweiterten Prüfungen bestand. Der getrennte Schlüsselbundtest lief mit Testeinträgen. Nur synthetische Beispiele und keine Nutzerdokumente oder persönlichen Signaturen in diesem Arbeitsstand.

## AC-28 · Hauptfenster, Build 52

- Rot auf Build 51. Der Test in tests/onboarding.py meldete die lange Beschriftung. Im AppKit-Test blieb das Kürzel bei ausgeschaltetem Schalter blau.
- Grün nach der Änderung. Mit PUBLIC_UPDATES=1 liefen bash scripts/build.sh und bash scripts/test.sh erfolgreich. Der Pixeltest erkennt ein leeres Kürzel, farbige Striche im ausgeschalteten Zustand und Abweichungen beim Farbwechsel.
- Im separaten AppKit-Test mit künstlichen Zeichen beide Sprachen und beide Erscheinungsbilder geprüft. Jeweils alle drei Tinten durchlaufen, erst ausgeschaltet, dann eingeschaltet und wieder ausgeschaltet. Die Unterschrift behielt die gewählte Tinte. Der Schalter stand ganz rechts neben dem kurzen Text. Der Hinweis zum Ablegen der PDFs blieb zentriert. Ohne Kürzel verschwanden die zugehörige Vorschau, der Trenner und der Schalter.
- Die Tests für das Einfärben vorhandener Zeichen und das optionale Ergänzen fehlender Kürzel in PDFs blieben grün.
