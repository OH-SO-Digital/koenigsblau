# Prüfläufe

## AC-14 · 30.12.2026

- Rot auf Build 42. Die Lokalisierungsprüfung findet keinen deutschen Link. Der isolierte AppKit-Test zählt in beiden Erscheinungsbildern null Links im Dialog.
- Grün auf Build 43. Das Infofenster öffnet genau die verlangte Adresse bei einem Klick. Im Test wurde der Aufruf am Übergang an den Browser abgefangen. Deutsch und Englisch, jeweils hell und dunkel.
- Grün mit bash scripts/build.sh und bash scripts/test.sh. Die Tests für den privaten Update-Kanal und den Hinweis in der Titelleiste bestehen. Signaturen von DMG und eingebetteter App geprüft.

## AC-15 · 30.12.2026

- Rot auf Build 43. Die Prüfung der lokalisierten Ressourcen meldete das fehlende deutsche Intro.
- Rot im isolierten AppKit-Probelauf. Nach dem Wechsel des Erscheinungsbilds blieb der ursprüngliche Introfilm aktiv.
- Grün auf Build 44 mit bash scripts/build.sh und bash scripts/test.sh. AVFoundation liest die vier lokalisierten Filme mit jeweils 12,5 Sekunden. Die Tests prüfen das einmalige Abspielen, das Überspringen bei bestehendem Profil und die Einstellung für reduzierte Bewegung.
- Grün im separaten AppKit-Testfenster ohne Nutzerdaten. Die Wiedergabe lief bei Wechseln zwischen Hell und Dunkel weiter. Filmende, Escape, erneutes Abspielen, zweiter Start und manuelle Wiedergabe mit Beispielprofil bestanden.
- Grün für die lokalen Signatur- und Inhaltsprüfungen des Test-DMG. Keine öffentliche Freigabe. Die Verteilungsprüfung von macOS meldet das fehlende Ticket für Build 44.

## AC-16 · 30.12.2026

- Rot mit den früheren Branch-Filtern. Der lokale Workflow-Test meldet den fehlenden Standardbranch.
- Grün nach Aufnahme des verwendeten Branches in beide Push-Filter. Die Auslöser für Änderungen an main und Pull Requests bleiben aktiv.

- Die GitHub-Läufe [ci](https://github.com/OH-SO-Digital/koenigsblau/actions/runs/52808181952) und [security](https://github.com/OH-SO-Digital/koenigsblau/actions/runs/52808182011) des ersten Stands mit korrigierten Auslösern bestanden.

## AC-17 bis AC-19 · Build 45

- Vor der Änderung enthielt die Kopie noch Dokumenteigenschaften. Die neuen Prüfungen zu Dateirechten und Sandbox schlugen zunächst fehl.
- Lokaler Build und Tests bestanden mit synthetischen PDF-Dateien. Der Vergleich des App-Symbols gegen die Projektdatei bestand.
- Ein separat signiertes Testprogramm mit den privaten App-Berechtigungen prüfte die Ausgabe, die Miniaturansicht, das Löschen der Karte, den Wechsel des Zielordners bei fehlenden Rechten und die isolierten Schlüsselbundfälle. Die Ordnerwahl wurde im Test durch eine Funktion ersetzt.
- Die Prüfung der Notarisierung und der GitHub-Einstellungen erfolgt unabhängig vom Build. Ein erfolgreicher Build allein belegt beides nicht.
