# AC-26 · 2026-12-30

## Reproduktion

Beim ersten Einfügen eines Textfelds in eine leere Testkarte aus dem temporären Container öffnete Apple Vorschau eine ungesicherte Kopie. Der Dateidialog bot die Endung „Kopie.pdf“ an und die Originaldatei blieb unverändert. Ein zweiter Test im Application-Support-Ordner des Containers sowie ein Test mit aktivierten zuletzt verwendeten Dokumenten ergaben ebenfalls eine Kopie. Der Test in tests/onboarding.py schlug auf Build 49 wegen der fehlenden Dateiwahl fehl.

## Nach der Änderung

- Ein isolierter, signierter Test mit den gleichen Sandbox-Rechten wählte vor dem Öffnen über NSSavePanel eine lokale Testdatei außerhalb des Containers. Nach einer Textanmerkung in Vorschau und ⌘S blieb der Dateiname gleich. Das Testprogramm beobachtete eine Änderung der Originaldatei.
- PUBLIC_UPDATES=1, bash scripts/build.sh und bash scripts/test.sh liefen für Build 50 erfolgreich. Die Dateiprüfung deckt atomare Schreibvorgänge, unveränderte Nachbardateien, den Import einer separaten Kopie und den Schutz vor Überschreiben ab.
- AppKit mit künstlichen Pfaden für Unterschrift und Kürzel, Deutsch und Englisch, Hell und Dunkel. Neue Karte sichern, Kopie importieren, Bestätigung abbrechen und erneut bestätigen. Die Dateiauswahl und die Bestätigungsantwort wurden im Testprogramm vorgegeben, die Profilablage lag im Arbeitsspeicher. Keine echten Unterschriften verwendet.
