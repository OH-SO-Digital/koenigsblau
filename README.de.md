# Königsblau

[**Aktuelles DMG herunterladen**](https://github.com/OH-SO-Digital/koenigsblau/releases/latest) · [English](README.md)

Die App, das Signaturformular und der Anleitungsfilm folgen der macOS-Sprachwahl (Deutsch oder Englisch) und dem hellen oder dunklen Erscheinungsbild. Das Unterschriftsfeld der Karte bleibt weiß.

Eine native App für Apple Silicon ab macOS 13. Sie färbt eine bereits mit Vorschau eingefügte schwarze Vektorunterschrift in Königsblau, Türkisblau oder Blauschwarz ein.

## Anwendung

Der 12,5 Sekunden lange Kurzfilm zeigt die Farbwahl und das Ablegen eines PDFs. „Überspringen“ oder Escape führt direkt zur Einrichtung. Bei vorhandenem Profil oder aktivierter Option „Bewegung reduzieren“ startet der Film nur auf Wunsch. „Königsblau → Kurzfilm ansehen“ spielt ihn erneut ab.

1. Wer auch mit Kürzel paraphieren möchte, schaltet „Kürzel“ ein. Sonst bleibt das rechte Feld grau. „Signaturkarte öffnen“ wählen und die leere PDF mit „Sichern und öffnen“ in einem privaten, lokalen Ordner ablegen. Die Karte öffnet sich in der Apple-Vorschau-App. Bei Bedarf zeigt „Anleitungsfilm ansehen“ die Einrichtung und Verwendung Schritt für Schritt.
2. In Vorschau auf „Unterschreiben“ klicken. Fehlt die Taste, erst „Markierungen“ anklicken.
3. Falls nötig, dunkel auf weißem Papier unterschreiben. In Vorschau „Kamera“ wählen, das Blatt vor die Kamera halten, die Schrift an der blauen Linie ausrichten und mit „Fertig“ bestätigen. Alternativ die Unterschrift in Vorschau per Trackpad erstellen.
4. Die schwarze Unterschrift links einsetzen. Falls aktiviert, rechts das Kürzel als eigene schwarze Vorschau-Unterschrift einsetzen. Mit ⌘S sichern und die Vorschau in Königsblau bestätigen. Unter „Königsblau → Signaturkarte bearbeiten …“ lässt sich das Kürzel später ergänzen, ersetzen oder einzeln entfernen.
5. In Apple Vorschau dieselbe schwarze Unterschrift, das gespeicherte Kürzel oder beides in die gewünschten PDFs einsetzen und jedes Dokument mit ⌘S sichern. In Königsblau die Tinte wählen. Ein PDF oder mehrere gemeinsam auf das blaue Feld oder das App-Symbol ziehen. Die Kopien liegen neben den Originalen. Fehlt die Schreibberechtigung, wählst du einen Zielordner für den Stapel. Die App entfernt Dokumenteigenschaften und XMP-Metadaten auf Dokumentebene. Prüfe vor dem Teilen auch Inhalte, Kommentare und Anhänge auf persönliche Angaben. Bewahre das Original für die Archivierung auf. Je nach Tinte endet ihr Dateiname auf `_sig_blue.pdf` (Königsblau), `_sig_turquoise.pdf` (Türkisblau) oder `_sig_dark_blue.pdf` (Blauschwarz). Bei gleichen Namen folgt eine Nummer.
6. Unter der Zusammenfassung zeigt Königsblau jede eingefärbte Seite einmal mit Dateinamen und Seitenzahl. Zum Vergrößern das Miniaturbild anklicken. Die nächste Verarbeitung ersetzt die Vorschauen. Verursacht ein PDF einen Fehler, laufen die übrigen Dateien weiter.

Falls Vorschau eine Kopie angelegt hat, über „Gespeicherte Karte auswählen …“ die ausgefüllte PDF wählen. Der Dateiname ist frei wählbar. Bei einer Karte mit zwei Zeichen vorher „Kürzel“ aktivieren. Die PDF bleibt nach der Einrichtung erhalten. Bei Bedarf die Karte und ihre Kopien selbst löschen.

Beim ersten Start ist Königsblau ausgewählt. Die App speichert die letzte Auswahl im Farbmenü automatisch und öffnet sich beim nächsten Start wieder mit dieser Tinte. Beim Farbwechsel zeigt das Unterschriftsfeld sofort die gewählte Tinte. Bereits gespeicherte Dateien und ihre Seitenvorschauen behalten ihre Farbe. Profile aus 2.2 funktionieren weiterhin. „Vorschaubild ergänzen“ liest die passende Unterschrift einmalig über die Karte ein. Der Papierkorb im blauen Feld löscht nach der Bestätigung „Wirklich löschen?“ das lokale Profil einschließlich Bild. Die App fügt die vollständige Unterschrift nie selbst ein.

### Fehlende Kürzel ergänzen

Vorhandene schwarze Zeichen von der Signaturkarte färbt Königsblau immer ein. Wer ein Kürzel hinterlegt hat, kann zusätzlich „Fehlende Kürzel unten rechts ergänzen“ einschalten. Der Schalter startet ausgeschaltet. Aktiviert gilt er auch für Dokumente ganz ohne Unterschrift und für jedes PDF im Stapel.

Königsblau ergänzt unten rechts pro Seite ein Kürzel, wenn weder deine Unterschrift noch dein Kürzel erkannt wurde und die Seite kein erkanntes Unterschriftenfeld hat. Bereits bearbeitete Seiten mit einer Markierung dieser Version bleiben frei von weiteren Abdrücken. Berücksichtigt werden PDF-Signaturfelder und typische einzelne Textzeilen wie „Unterschrift“ oder „Signature“. Gescannte Felder, reine Linien oder abweichende Beschriftungen können unentdeckt bleiben. Vor dem Teilen die Kopien prüfen. Die Vorschau der geänderten Seiten zeigt „Kürzel ergänzt“ für neu gesetzte Zeichen.

Die Erkennung unterstützt nur die gelernten schwarzen Vektorformen aus Vorschau. Scans, Fotos, Signaturen anderer Anwendungen und neu geschriebene Varianten werden nicht unterstützt. Die Erkennung prüft keine Identität. Das Ergebnis vor der Weitergabe ansehen.

## Film exportieren

Der lokale Screencast zeigt die Apple-Vorschau-App und Königsblau mit einer künstlichen Testform. Die Kameraauswahl wird erklärt, ohne ein Kamerabild aufzuzeichnen. Über „Kapitel“ lässt sich die Einrichtung überspringen. Mit `bash scripts/film.sh` kopierst du alle vier Varianten nach `.build/film/`.


## Lokaler Build

Auf einem Apple-Silicon-Mac mit Xcode Command Line Tools, Python 3, CMake, Ninja, pkg-config und jpeg-turbo im Suchpfad von pkg-config ausführen.

    brew install cmake ninja pkgconf jpeg-turbo
    bash scripts/build.sh
    bash scripts/test.sh

Der Build prüft die SHA-256-Werte der Abhängigkeiten in scripts/deps.sh. Er bindet qpdf und libjpeg-turbo statisch ein und liefert Sparkle 2 als Framework mit. Die letzte Ausgabezeile nennt den neuen App-Ordner. WORK kann auf ein absolutes Build-Verzeichnis zeigen. Die Tests verwenden synthetische PDF-Daten.

Das Installationsfenster wird von scripts/installer.sh mit uv und dmgbuild 2.0.0 erstellt. Es enthält die App und einen Link auf /Applications. Das klassische App-Symbol liegt in Resources/AppIcon.icns.

Für die Distribution SIGN_IDENTITY und NOTARY_PROFILE lokal für Developer ID und das bestehende Schlüsselbundprofil setzen. Nach Prüfung des App-Ordners bash scripts/release.sh mit dem Ordner als einzigem Argument ausführen. Das Skript übermittelt App und DMG zur Notarisierung an Apple. Das DMG liegt danach im neuen release-Unterordner des Build-Verzeichnisses.

## Updates

Private Builds fragen keine Updates ab. Bei öffentlichen Builds prüft Sparkle auf Wunsch die signierte Versionsliste. Die Anwendung sendet keine Nutzungsstatistiken. [Releases, Updates und Abrufzahlen](RELEASE.md) erklärt die einzelnen Schritte.

## Anbieterin, Autor und Lizenz

Anbieterin und Rechteinhaberin ist die OH-SO Digital GmbH, Hamburg. Autor ist Matthias Schrader. © 2026 OH-SO Digital GmbH.

[Impressum und Datenschutz](Impressum.txt) sind auch im App-Menü offline verfügbar.

Der eigene Code steht unter der [Apache License 2.0](LICENSE). [NOTICE](NOTICE) nennt die Fremdkomponenten. Die jeweiligen Lizenztexte liegen im App-Bundle unter Contents/Resources/Lizenzen.

This software is based in part on the work of the Independent JPEG Group.
