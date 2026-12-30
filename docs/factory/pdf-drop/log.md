# PDFs ablegen

- 2026-12-30 · Beobachtung · Der Nutzer meldet ein Haken beim Drag-and-drop auf das Feld. Die Tests auf Build 52 waren grün, erfassten aber nur die Übergabe bereits verfügbarer URLs.
- 2026-12-30 · Messung · Beim Überfahren fragt die App alle Dateipfade an. Das Fenster beginnt bereits während des Drops mit der Aktualisierung. Die beiden Bildvorschauen melden sich bei AppKit separat für Bilddaten und PDF an.
- 2026-12-30 · Annahme · Das Ablagefeld soll als ein Ziel reagieren. Auswahl, Reihenfolge und die Verarbeitung der PDFs bleiben unverändert.
- 2026-12-30 · Umsetzung · Bei der ersten PDF die Suche beenden, die Markierung beim Bewegen beibehalten und nur das gesamte Feld als Ziel anmelden. Beim Ablegen alle URLs vor der Rückgabe übernehmen. Die App aktualisiert ihr Fenster danach.
- 2026-12-30 · Ergebnis · In der Messung mit 200 verzögert gelieferten Dateipfaden sinkt die Wartezeit beim Eintritt von rund 50 auf 1 ms. Beim Loslassen bleibt das Übernehmen aller Pfade nötig. Die PDF-Verarbeitung bleibt unverändert.
