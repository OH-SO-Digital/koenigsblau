---
station: spec
status: ready
track: full
feature: signaturfilm
audience: tech
---

# Lokales Unterschriftsprofil

- AC-3: Erst nach ausdrücklicher Bestätigung entfernt Königsblau das lokale Vorschaubild und die Vergleichswerte. Auch bei macOS-Fehler −25244 muss die App das Ergebnis verifizieren. Bleiben Daten erhalten oder ist die Kontrolle unmöglich, meldet sie den Fehler. Nach Erfolg bleibt die App auch bei einem Neustart uneingerichtet und eine neue Einrichtung ist möglich. Abbrechen verändert keine Daten. Andere Schlüsselbundeinträge, Apple Vorschau und PDFs bleiben unverändert.

- AC-4: Unter dem Unterschriftsfeld stehen „Probleme?“ und der Filmlink gemeinsam zentriert. Im Ruhezustand folgt der kleine Hinweis direkt darunter. „Bereit“ und leere Ergebnisfelder entfallen. Fortschritt, Fehler und Ergebnisse bleiben sichtbar, sobald sie anfallen.

- AC-5: Eine in Apple Vorschau platzierte gelernte Unterschrift wird auch auf um 90, 180 oder 270 Grad gedrehten PDF-Seiten erkannt. Die Kopie übernimmt die ursprüngliche Position, Form und Seitendrehung. Das Original bleibt unverändert. Andere Formen erzeugen keine Kopie.

- AC-6: Nach dem Speichern zeigt die App genau die geänderten Seiten der Kopien als Miniaturen mit Dateinamen und Seitenzahl. Bei mehreren Unterschriften pro Seite genügt eine Miniatur. Ein Klick vergrößert die gewählte Seite.
- AC-7: Ein gemeinsamer Drop oder das Öffnen mehrerer PDFs verarbeitet jede Datei einmal. Nicht passende Dateien haben keine Vorschau und verhindern keine weiteren Kopien. Die Zusammenfassung nennt die Anzahl der erfolgreichen Dateien im Stapel.

- AC-8: Die gewählte Tinte aktualisiert sofort die gespeicherte Unterschrift im Hauptfenster, ihre Beschriftung und die angekündigte Dateiendung. Blauschwarz ist leicht aufgehellt. Die Kopien erhalten je nach Farbe die englische Endung _sig_blue.pdf, _sig_turquoise.pdf oder _sig_dark_blue.pdf. Gleichnamige Kopien werden pro Farbe nummeriert. Die gespeicherte Vorlage und frühere Ausgaben bleiben unverändert.

- AC-9: „Über Königsblau“, das offline verfügbare Impressum, Finder und Repository nennen OH-SO Digital GmbH als Rechteinhaberin. Matthias Schrader bleibt Autor. Lizenz und Fremdhinweise liegen der App bei.
- AC-10: Private Builds starten keinen Updater. Bei öffentlichen Builds kann man die Suche ein- und ausschalten oder manuell auslösen. Ein verfügbarer neuer Build erscheint dezent in der Titelleiste. Sparkle prüft Feed und Update vor dem Entpacken. Keine stille Installation, kein Systemprofil.
- AC-11: Das Release trennt DMG, Update-ZIP und signierten Feed. Getrennte GitHub-Zähler messen Abrufe, ohne Nutzer oder Dokumente zu erfassen.

- AC-12: Die App nutzt beim Start die macOS-App-Sprache Deutsch oder Englisch mit Englisch als Rückfall. Dialoge, Menüs, Hilfen, Film, Formular, Fehler und Seitenvorschau gehören dazu. Produktname und Dateiendungen bleiben gleich.
- AC-13: Die App folgt auch während der Laufzeit dem hellen oder dunklen Erscheinungsbild. Die Karte übernimmt das Design beim Erstellen. Auf dem weißen Signaturfeld und den PDF-Seiten bleibt die Tinte unverändert. Der Film behält beim Wechsel seine Position.

- AC-14: „Über Königsblau“ zeigt unter den Lizenzhinweisen einen Link „Königsblau auf GitHub“ bzw. „Königsblau on GitHub“. Erst ein Klick öffnet https://github.com/OH-SO-Digital/koenigsblau im Standardbrowser.

- AC-15: Ein kurzer, überspringbarer Film zeigt beim ersten Start das PDF aus Vorschau, die drei Tinten, den Drop und die Kopie. Der Film endet nach höchstens 15 Sekunden und führt zur Einrichtung. Er nutzt die App-Sprache und das Erscheinungsbild, bleibt im Menü abrufbar und startet bei vorhandenem Profil oder reduzierter Bewegung nur auf Wunsch.

- AC-16: Automatische Builds und die Sicherheitsprüfung laufen für den privaten Standardbranch und bei Änderungsvorschlägen. Der geschützte Branch verlangt beide Prüfergebnisse sowie ein Review.
- AC-17: Kopien und leere Signaturkarten enthalten keine Dokumentinformationen oder XMP-Metadaten. Das Original bleibt unverändert.
- AC-18: Der private Build ist sandboxed und benötigt keine Netzwerkfreigabe. Falls ein Ablageort fehlt, fragt die App nach einem Zielordner, auch im Stapel. Profil und Signaturkarte bleiben lokal.
- AC-19: Das klassische Symbol wird aus dem Projekt geliefert. App und DMG werden separat signiert, notarisiert und geprüft.
