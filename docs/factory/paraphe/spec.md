---
station: spec
status: ready
track: full
feature: paraphe
audience: tech
---

# Karte, Profil und Ausgabe

- AC-20: Die deutsche und englische Rechtsansicht zeigen den Projektlink. Er steht auch in NOTICE und lässt sich im Lizenzordner öffnen.
- AC-21: Ein standardmäßig inaktiver Schalter steuert das graue Feld auf der Karte in Deutsch und Englisch, hell und dunkel.
- AC-22: Die Erkennung nutzt die sichtbare Lage auch nach Verschiebungen. Unvollständige, mehrdeutige und doppelte Formen werden abgewiesen.
- AC-23: Ein lokales Profil speichert optional die zweite Form mit eigener Vorschau. Bestehende Profile bleiben lesbar. Entfernen des Kürzels erhält die Unterschrift.
- AC-24: Jede bekannte Form wird separat erkannt, unabhängig von Reihenfolge, Seite und Eingabedatei. Fremde Formen bleiben unverändert. Auch Pfade in gemeinsamen Grafikzuständen bleiben erkennbar. Der separate, anfangs ausgeschaltete Schalter erlaubt zusätzlich genau einen Abdruck unten rechts pro Seite ohne gelernte Zeichen und ohne erkennbares Unterschriftenfeld. Bereits bearbeitete Seiten werden vor doppeltem Stempeln geschützt.
- AC-25: Option, Bestätigung, Löschung und Hauptansicht zeigen den tatsächlichen Zustand. Die Unterschrift und das aktive Kürzel folgen allen drei Farben.
- AC-28: Im Hauptfenster steht „Kürzel ergänzen“ (englisch „Add initials“) mit dem Schalter unten rechts im Ablagefeld. Bei ausgeschaltetem Schalter bleibt das Kürzel auch bei einem Farbwechsel grau. Ohne gespeichertes Kürzel verschwinden Vorschau, Trennlinie und Schalter. Die PDF-Ausgabe bleibt unverändert.

## Grenzen und Messung

Ein optionales Feld in der vorhandenen lokalen Schlüsselbundstruktur hält Bild und Vergleichswerte. Kein separates Konto. Nur die überwachte Karte darf neue Formen nach Bestätigung speichern. Eine geänderte Karte erfordert eine neue Prüfung. Kein automatischer Aufruf von GitHub. Synthetische Tests messen die zwei Ausgabevarianten und prüfen Fremdformen und Originale.
