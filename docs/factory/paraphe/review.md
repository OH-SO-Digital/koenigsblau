---
station: review
status: ready
track: full
feature: paraphe
audience: tech
open_high_findings: 0
---

# Review der optionalen Paraphe

Drei getrennte statische Prüfrunden mit jeweils einem neuen Reviewer für die Funktion und einem für Datenhaltung, Bestätigung und Löschung. Kein externer Modellvergleich. Die Prüfung der Datenhaltung ist auf die defensiven Anforderungen der Änderung begrenzt.

| Schwere | Bereich | Stelle | Befund und Stand |
|---|---|---|---|
| hoch | Code und Datenhaltung | src/main.swift, src/Card.swift | Unterschiedliche Lesestände beim Bestätigen. Behoben durch ein gemeinsames Abbild der Datei und Vergleich vor dem Speichern. |
| mittel | Code | src/Card.swift | Ein beschnittener Pfad konnte in ein Feld passen. Sichtbare Tinte, Größenverhältnis und vollständige Form werden verglichen. Tests mit zwei Konturen und einem halben Balken bestanden. |
| mittel | Code | tests/main.swift | Die Trefferanzahl allein belegt die Farbe nicht. Jetzt werden auch Pfade, Farbwerte, Positionen und jedes Original verglichen. |
| niedrig | Datenhaltung | SECURITY.md | Einzel- und Gesamtlöschung beschrieben. |
| niedrig | Tests | tests/keychain.swift, tests/onboarding.py | Schlüsselbund bewusst als separater signierter Test, um lokale Einträge im normalen Lauf zu vermeiden. Zusätzlicher Verhaltenstest für die geänderte Karte in Swift und isoliert in AppKit. |
| mittel | Code | src/Card.swift | Kleine verdeckte Teile bei unveränderten Außenmaßen können innerhalb der Toleranz liegen. Akzeptiert für die unveränderte Karte aus Vorschau. Eine strengere Konturprüfung verwarf reguläre, dünn auslaufende Teststriche. Die vollständige Form wird vor Übernahme angezeigt und erfordert Bestätigung. |

## Runden

1. Prüfung der Zuordnung, Dateifassung, Messbarkeit und lokalen Speicherung.
2. Nachprüfung der festen Dateifassung und der sichtbaren Formen. Ergänzung der Löschhinweise und eines rechteckigen Beschnittfalls.
3. Nachprüfung der Bestätigung, der Ausgabe und der Hinweise. Die Toleranz für auslaufende Striche wurde im abschließenden Testlauf angepasst. Keine offenen hohen Befunde.

## Wert-Signal messbar

Ja. Je Tinte werden beide Varianten anhand der tatsächlichen farbigen Vektorpfade gemessen und mit den Originalen verglichen. Die Tests melden auch abweichende Fremdzeichen.

## Ergänzung zur seitenweisen Platzierung

Eine getrennte Funktions- und Datenschutzprüfung hat weitere Fälle für AC-24 ergeben. Zwei hohe Befunde betrafen unmittelbar aufeinanderfolgende Füllungen ohne erneuten Farbbefehl und bereits gesetzte Kürzel nach Zusammenführung der Inhaltsströme. Beide sind durch zusätzliche Testfälle und die Nachprüfung abgedeckt. Die geteilte Rotation und weitere Beschriftungen wurden ebenfalls ergänzt. Der Hinweis bei eingeschaltetem Schalter beschreibt jetzt, wann die App kein zusätzliches Kürzel setzt. Die Prüfung bestätigt pro Seite die Anzahl der Verweise auf den Abdruck. Keine offenen hohen Befunde.
