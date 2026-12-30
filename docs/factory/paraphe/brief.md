---
station: intake
status: ready
track: full
feature: paraphe
audience: po
issue: 1
priority: now
value_who: Menschen, die PDF-Seiten in Apple Vorschau paraphieren
value_signal: Zahl der korrekt eingefärbten Testfälle mit Kürzel
value_source: Lokale Prüfung der Kopien für Kürzel allein und beide Zeichen
value_direction: steigen
value_baseline: 0 von 2
value_target: 2 von 2
value_window: 7 Tage
value_guardrail: Unbekannte Zeichen und Originale bleiben unverändert
risk_assumption: Die beiden Felder lassen sich anhand der sichtbaren Position unterscheiden
risk_test: Auf einer Testkarte steht das Kürzel im Dateiaufbau vor der Unterschrift
risk_stop: Die App lernt ein falsches Zeichen
---

# Optionales Kürzel für die Signaturkarte

> Nur wenn eine Kürze vorhanden ist, wird es auch angezeigt in der UI vorne und natürlich ausgetauscht, aber die Option soll es geben.

Wer Dokumente paraphiert, kann neben der Unterschrift ein zweites Zeichen aus Apple Vorschau speichern. Die Funktion bleibt ausgeschaltet, bis man sie auf der Signaturkarte auswählt. Zusätzlich soll das GitHub-Projekt im Impressum und bei den Lizenzen sichtbar sein.

## Ganzer oder kurzer Weg

Der Nutzen ist klar. Die Änderung betrifft Karte, Profil, Anzeige und die Verarbeitung aller PDFs. Dafür braucht es den ganzen Weg. Bestehende Profile sollen beim ersten Start unverändert bleiben.
