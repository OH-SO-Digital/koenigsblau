# Signaturkarte sichern

- 2026-12-30 · Fund · Vorschau erstellt auf diesem Mac beim Einfügen einer Textanmerkung eine Kopie, wenn die PDF im Sandbox-Ordner liegt. Der Dateiname der ursprünglichen Karte bleibt unverändert.
- 2026-12-30 · Vergleich · Gleiches Ergebnis in Application Support und beim Ändern der Einstellung für zuletzt verwendete Dateien. Nach der Wahl einer lokalen Datei per NSSavePanel wird dieselbe PDF aktualisiert.
- 2026-12-30 · Lösung · AC-26 an der Dateigrenze prüfen. Den gewählten Speicherort respektieren und Kopien nur nach expliziter Auswahl prüfen.
- 2026-12-30 · Präzisierung · Ein fester Name, ein Speicherort und keine Dateiverwaltung in der Oberfläche. Die Auswahl aus Build 50 entfällt.
- 2026-12-30 · Vergleich · Im privaten Dokumentenordner des Containers, im Gruppencontainer und in Application Support erzeugt Vorschau eine Kopie. In einem eigenen Ordner im Benutzerverzeichnis aktualisiert ⌘S das Original.
- 2026-12-30 · Entscheidung · Den lokalen Arbeitsordner auf ~/.koenigsblau/ beschränken. Das signierte App-Paket bleibt unverändert, das Ausgabeverhalten für eingefärbte PDFs bleibt bestehen.
- 2026-12-30 · Ergebnis · AC-27 in Apple Vorschau und separat in AppKit mit künstlichen Zeichen geprüft. Keine Dateiauswahl, eine feste Arbeitsdatei, vorhandene Unterschrift bleibt beim Ergänzen des Kürzels erhalten.
