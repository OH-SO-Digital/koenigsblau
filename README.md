# Unterschrift Blau

Eine native App für Apple Silicon ab macOS 13. Sie färbt eine bereits mit Vorschau eingefügte schwarze Vektorunterschrift in Königsblau, Türkisblau oder Blauschwarz ein.

## Anwendung

1. Im Onboarding die Signaturkarte öffnen. In Vorschau über die Markierungsleiste eine Unterschrift einfügen und mit ⌘S sichern.
2. In der App die erkannte Unterschrift bestätigen und die Tinte wählen.
3. Ein PDF auf die App ziehen. Die Kopie liegt neben dem Original und endet auf _sig-ms.pdf. Bei gleichen Namen folgt eine Nummer.

Immer dieselbe gespeicherte Vorschau-Signatur verwenden. Eine neu geschriebene Unterschrift hat andere Kurven. Scans werden nicht unterstützt. Die Erkennung prüft keine Identität. Das Ergebnis vor der Weitergabe ansehen.

## Lokaler Build

Auf einem Apple-Silicon-Mac mit Xcode Command Line Tools, Python 3, CMake, Ninja, pkg-config und jpeg-turbo im Suchpfad von pkg-config ausführen.

    brew install cmake ninja pkgconf jpeg-turbo
    bash scripts/build.sh
    bash scripts/test.sh

Der Build lädt die in scripts/deps.sh festgelegten Quellen, prüft SHA-256 und bindet qpdf und libjpeg-turbo statisch ein. Die letzte Ausgabezeile nennt den neuen App-Ordner. WORK kann auf ein absolutes Build-Verzeichnis zeigen. Die Tests verwenden synthetische PDF-Daten.

Für die Distribution SIGN_IDENTITY und NOTARY_PROFILE lokal für Developer ID und das bestehende Schlüsselbundprofil setzen. Nach Prüfung des App-Ordners bash scripts/release.sh mit dem Ordner als einzigem Argument ausführen. Das Skript übermittelt App und DMG zur Notarisierung an Apple. Das DMG liegt danach im neuen release-Unterordner des Build-Verzeichnisses.

## Urheber und Lizenz

Autor und Herausgeber ist Matthias Schrader. Copyright © 2026 Matthias Schrader.
Der eigene Code steht unter der [Apache License 2.0](LICENSE). [NOTICE](NOTICE) nennt die Fremdkomponenten. Die jeweiligen Lizenztexte liegen im App-Bundle unter Contents/Resources/Lizenzen.

This software is based in part on the work of the Independent JPEG Group.
