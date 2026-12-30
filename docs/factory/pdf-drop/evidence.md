# AC-29 · Build 53

## Reproduktion und Tests

- Build 52 bestand den bisherigen Test für vorhandene PDF-URLs. Der neue Test in tests/main.swift war nacheinander rot für das vorzeitige Abfragen des zweiten Dateipfads, den synchronen Aufruf der Fensterlogik und die eigene Registrierung der Bildvorschau.
- Unter Build 53 sind die drei Prüfungen grün. Ein separater lokaler AppKit-Test nutzte die echte DropView mit synthetischem NSDraggingInfo und einer eigenen NSPasteboard. Das Testfenster lief ohne Zugriff auf das gespeicherte Profil und ohne Vordergrundwechsel. Es gab keinen manuellen Finder-Test.
- PUBLIC_UPDATES=1 mit bash scripts/build.sh und bash scripts/test.sh lief erfolgreich. Die schon auf Build 52 sichtbaren Diagnoseausgaben von Sandbox und CoreGraphics traten mit den synthetischen Testdaten wieder auf.
- Zwei direkt aufeinanderfolgende Drops mit 200 Positionsmeldungen, vier PDFs und einer Bilddatei. Vier Ausgaben in Auswahlreihenfolge mit vier lesbaren Seitenvorschauen. Alle vier Originale blieben bytegleich.

## Messung

Beim Ziehen liefern NSPasteboardItemDataProvider die Datei-URLs erst auf Anfrage. Gemessen wird die Aufrufdauer der AppKit-Methoden, ohne PDF-Rendering und ohne tatsächliche Mausbewegung. Beispielwerte in Millisekunden auf demselben Mac.

| PDFs | Eintritt 52 | Eintritt 53 | Loslassen 52 | Loslassen 53 |
| --- | ---: | ---: | ---: | ---: |
| 1 | 0,51 | 0,49 | 0,02 | 0,10 |
| 10 | 2,18 | 0,43 | 0,06 | 1,91 |
| 50 | 8,78 | 0,58 | 0,31 | 8,55 |
| 200 | 49,96 | 0,98 | 1,21 | 49,54 |

Diese Messreihe nutzt für die Übergabe nur das Sammeln der URLs. Die Arbeit zum Übernehmen der Auswahl fällt erst bei einem tatsächlichen Drop an. Bei 200 bereits verfügbaren lokalen URLs dauerte das Lesen in Build 53 rund 5 ms. Bei einer separaten Messung einer einzelnen PDF mit aufgeschaltetem App-Fenster und pausierter PDF-Warteschlange sank die Zeit bis zur Rückgabe von 3,23 ms auf 0,05 ms. Die App speicherte die Kopie und lieferte eine Vorschauseite. Die Zeiten sind Beobachtungen und keine Grenzwerte der Tests.
