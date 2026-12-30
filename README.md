# Unterschrift Blau

Eine native App für Apple Silicon ab macOS 13. Sie färbt eine bereits mit Vorschau eingefügte schwarze Vektorunterschrift in Königsblau, Türkisblau oder Blauschwarz ein.

## Anwendung

1. Beim ersten Start führt ein interaktiver Beispielfilm durch die Einrichtung. Wer bereits eine Unterschrift in Apple Vorschau hat, überspringt die beiden Schritte für Papier und Kamera per Kontrollkästchen. Über „Anleitungsfilm ansehen“ ist der Film später erneut abrufbar.
2. „Signaturkarte in Vorschau öffnen“ wählen. In Vorschau auf „Unterschreiben“ klicken. Fehlt die Taste, erst „Markierungen“ anklicken.
3. Falls nötig, dunkel auf weißem Papier unterschreiben. In Vorschau „Kamera“ wählen, das Blatt vor die Kamera halten, die Schrift an der blauen Linie ausrichten und mit „Fertig“ bestätigen. Alternativ die Unterschrift in Vorschau per Trackpad erstellen.
4. Genau eine schwarze Unterschrift aus der Liste anklicken, in den Rahmen ziehen und die Karte mit ⌘S sichern. In Unterschrift Blau die Form prüfen und bestätigen.
5. In Apple Vorschau dieselbe schwarze Unterschrift in das gewünschte PDF einsetzen und mit ⌘S sichern. In Unterschrift Blau die Ausgabefarbe wählen und das PDF auf das Fenster ziehen. Die Kopie liegt neben dem Original und endet auf _sig_blue.pdf. Bei gleichen Namen folgt eine Nummer.

Das Vorschaubild im Fenster bleibt königsblau. Profile aus 2.2 funktionieren weiterhin. „Vorschaubild ergänzen“ liest die passende Unterschrift einmalig über die Karte ein. „Unterschrift löschen …“ löscht nach der Bestätigung „Wirklich löschen?“ das lokale Profil einschließlich Bild. Die App setzt keine Unterschrift in ein leeres PDF ein.

Die Erkennung unterstützt nur die gelernte schwarze Vektorform aus Vorschau. Scans, Fotos, Signaturen anderer Anwendungen und neu geschriebene Varianten werden nicht unterstützt. Die Erkennung prüft keine Identität. Das Ergebnis vor der Weitergabe ansehen.

## Film exportieren

Der Film wird lokal mit AppKit gezeichnet. Er verwendet ausschließlich eine fiktive Form. Für die optionale MP4-Ausgabe mit installiertem FFmpeg und libx264 genügt bash scripts/film.sh. Der Film liegt anschließend in .build/film/Signaturkarte.mp4. Die App benötigt kein FFmpeg.

## Lokaler Build

Auf einem Apple-Silicon-Mac mit Xcode Command Line Tools, Python 3, CMake, Ninja, pkg-config und jpeg-turbo im Suchpfad von pkg-config ausführen.

    brew install cmake ninja pkgconf jpeg-turbo
    bash scripts/build.sh
    bash scripts/test.sh

Der Build lädt die in scripts/deps.sh festgelegten Quellen, prüft SHA-256 und bindet qpdf und libjpeg-turbo statisch ein. Die letzte Ausgabezeile nennt den neuen App-Ordner. WORK kann auf ein absolutes Build-Verzeichnis zeigen. Die Tests verwenden synthetische PDF-Daten.

Das Installationsfenster wird von scripts/installer.sh mit uv und dmgbuild 2.0.0 erstellt. Es enthält die App und einen Link auf /Applications. PERSONAL_ICON kann beim lokalen Build auf eine eigene ICNS-Datei verweisen. Vor der Weitergabe die Nutzungsrechte des Icons prüfen.

Für die Distribution SIGN_IDENTITY und NOTARY_PROFILE lokal für Developer ID und das bestehende Schlüsselbundprofil setzen. Nach Prüfung des App-Ordners bash scripts/release.sh mit dem Ordner als einzigem Argument ausführen. Das Skript übermittelt App und DMG zur Notarisierung an Apple. Das DMG liegt danach im neuen release-Unterordner des Build-Verzeichnisses.

## Urheber und Lizenz

Autor und Herausgeber ist Matthias Schrader. Copyright © 2026 Matthias Schrader.
Der eigene Code steht unter der [Apache License 2.0](LICENSE). [NOTICE](NOTICE) nennt die Fremdkomponenten. Die jeweiligen Lizenztexte liegen im App-Bundle unter Contents/Resources/Lizenzen.

This software is based in part on the work of the Independent JPEG Group.
