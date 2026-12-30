# AC-26 · 2026-12-30

## Reproduktion

Beim ersten Einfügen eines Textfelds in eine leere Testkarte aus dem temporären Container öffnete Apple Vorschau eine ungesicherte Kopie. Der Dateidialog bot die Endung „Kopie.pdf“ an und die Originaldatei blieb unverändert. Ein zweiter Test im Application-Support-Ordner des Containers sowie ein Test mit aktivierten zuletzt verwendeten Dokumenten ergaben ebenfalls eine Kopie. Der Test in tests/onboarding.py schlug auf Build 49 wegen der fehlenden Dateiwahl fehl.

## Nach der Änderung

- Ein isolierter, signierter Test mit den gleichen Sandbox-Rechten wählte vor dem Öffnen über NSSavePanel eine lokale Testdatei außerhalb des Containers. Nach einer Textanmerkung in Vorschau und ⌘S blieb der Dateiname gleich. Das Testprogramm beobachtete eine Änderung der Originaldatei.
- PUBLIC_UPDATES=1, bash scripts/build.sh und bash scripts/test.sh liefen für Build 50 erfolgreich. Die Dateiprüfung deckt atomare Schreibvorgänge, unveränderte Nachbardateien, den Import einer separaten Kopie und den Schutz vor Überschreiben ab.
- AppKit mit künstlichen Pfaden für Unterschrift und Kürzel, Deutsch und Englisch, Hell und Dunkel. Neue Karte sichern, Kopie importieren, Bestätigung abbrechen und erneut bestätigen. Die Dateiauswahl und die Bestätigungsantwort wurden im Testprogramm vorgegeben, die Profilablage lag im Arbeitsspeicher. Keine echten Unterschriften verwendet.

# AC-27 · 2026-12-30 · Build 51

- Vor der Änderung scheiterte tests/onboarding.py an der zusätzlichen Dateiauswahl aus Build 50.
- Auf diesem Mac erzeugte Apple Vorschau beim ersten Bearbeiten im Dokumentenordner des Containers, im Gruppencontainer und in Application Support eine Kopie. Die private Arbeitsdatei unter ~/.koenigsblau/Signaturkarte.pdf wurde dagegen direkt geändert.
- Zwei Durchläufe mit signierter Test-App, den Sandbox-Rechten der Kartenfunktion, Card.create und der echten Apple-Vorschau-App. Eine Textanmerkung einsetzen und mit ⌘S sichern. Die App bemerkte beide Male eine Änderung an der gleichen Adresse. Vorschau öffnete auch bei noch offenem Fenster das neue Formular für das Kürzel. In beiden Durchläufen verschwand die Arbeitsdatei nach Abschluss.
- PUBLIC_UPDATES=1, bash scripts/build.sh und bash scripts/test.sh liefen erfolgreich. AC-26 und AC-27 prüfen denselben Pfad, atomare Dateiersetzung, paralleles Öffnen, Rückstände einer unterbrochenen Einrichtung, fremde Dateien und automatisches Aufräumen.
- Separater AppKit-Test mit künstlichen Vektorzeichen, Testordner und Profil im Arbeitsspeicher. Zwei Durchläufe auf Deutsch und Englisch, jeweils hell und dunkel. Unterschrift allein einrichten, Kürzel ergänzen, unveränderte Unterschrift prüfen, Einrichtung abbrechen und beide Zeichen gemeinsam übernehmen. Die Antwort im Bestätigungsdialog wurde simuliert. Keine echte Unterschrift oder Änderung am persönlichen Profil.
