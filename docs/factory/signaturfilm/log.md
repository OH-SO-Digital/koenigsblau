---
station: intake
status: ready
track: full
feature: signaturfilm
audience: tech
---

# Löschen eines übernommenen Profils

| Datum | Person und Rolle | Art | Inhalt | Ergebnis |
|---|---|---|---|---|
| 2026-12-30 | PO | Fund | Nach Bestätigung bleibt die Unterschrift sichtbar. | macOS meldet −25244. |
| 2026-12-30 | Codex, Entwicklung | Fund | Ein frisch angelegter Testeintrag im selben Prozess reicht zur Reproduktion nicht aus. | Zwei separat signierte Testprogramme mit dem Profilcode der Builds 33 und 34 reproduzieren −25244 beim Löschen. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Bei −25244 darf die App ausschließlich den Inhalt des zuvor ermittelten Eintrags ersetzen. Das Ergebnis wird erneut gelesen. | geändert |
| 2026-12-30 | Codex, Entwicklung | Fund | Build 33 kann den leeren Restwert nicht lesen. | Für den erneuten Start Build 34 verwenden. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-3 mit synthetischen Daten geprüft. | Abbrechen, Löschen, Fehlerfälle, Neustart, erneute Einrichtung und Schutz eines zweiten Eintrags bestanden. |
| 2026-12-30 | PO | Fund | Unter dem Unterschriftsfeld steht die Hilfe links und der kleine Hinweis zu weit unten. | Hilfe zentrieren, „Bereit“ entfernen und Abstand verkürzen. |
| 2026-12-30 | Codex, Entwicklung | Fund | AC-4 im bisherigen Fenster gemessen. Die leere Protokollansicht belegte zusammen mit der Statuszeile Platz. | Zwischen der Hilfezeile und dem Hinweis lagen 144 Punkte. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Annahme aufgrund des gezeigten Ruhezustands. Ergebnisse und Fehlermeldungen bleiben bei Bedarf sichtbar. | geändert |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-4 in AppKit mit künstlichem Profil geprüft. | Fensterinhalt 358 statt 490 Punkte hoch, Hinweis 12 Punkte unter der zentrierten Hilfe. |
| 2026-12-30 | Codex, Entwicklung | Fund | AC-5. Der Vergleich verwarf die gelernte Form auf einer um 270° gedrehten Seite. | Mit künstlicher Testform in Build 35 reproduziert. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Für den Vergleich zusätzlich die Ausrichtung der Seite berücksichtigen. Den Pfad beim Schreiben in Originalkoordinaten belassen. | geändert |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-5 mit 90°, 180°, 270° und geerbter Drehung sowie einer abweichenden Form geprüft. | Alle Tests bestanden. Beim lokalen Seitenvergleich änderte sich nur der Bereich der Unterschrift. |
| 2026-12-30 | PO | Fund | Nach dem Speichern fehlen Vorschauen der geänderten Seiten. Mehrere PDFs sollen in einem Vorgang verarbeitet werden. | AC-6 und AC-7 ergänzt. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Annahme aufgrund der gewünschten Eingabe mehrerer Dokumente. „Patch“ bedeutet hier Stapelverarbeitung. | wie empfohlen |
| 2026-12-30 | Codex, Entwicklung | Fund | Das separate Prüfprogramm erwartete beim Start einen Pfad als Argument und beendete sich beim Start über den Finder. | Temporären Testordner vorgegeben, Start und Vergrößerung erfolgreich geprüft. |
| 2026-12-30 | Codex, Entwicklung | Antwort | Mehrfachauswahl mit zwei gültigen Dateien und einer fehlerhaften Datei sowie mehrseitige Ausgabe und mehrere Treffer auf derselben Seite geprüft. | Zwei Kopien und drei Seitenvorschauen. Vergrößerung und Rückkehr zur Liste funktionieren. |
| 2026-12-30 | PO | Fund | Beim Farbwechsel zeigten Vorschaubild und Dateiname weiterhin Königsblau. Blauschwarz war zu dunkel. | AC-8 ergänzt. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Englische Zusätze blue, turquoise und dark_blue. Blauschwarz auf #274061 aufgehellt. | geändert |
| 2026-12-30 | Codex, Entwicklung | Fund | Build 37 nummerierte auch türkise Kopien mit dem Zusatz blue. | Im Regressionstest mit einer künstlichen Form reproduziert. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-8 mit drei Tinten und einem Wechsel während der Stapelverarbeitung geprüft. | Farbe in Vorschau und Menü stimmt überein. PDF-Farbe, Endung, Nummerierung und unveränderte Kontur bestätigt. |
| 2026-12-30 | PO | Entscheidung | OH-SO Digital GmbH als Rechteinhaberin nennen. Apache 2.0 und vorerst private Bereitstellung bei OH-SO. | AC-9 |
| 2026-12-30 | Codex, Entwicklung | Fund | Laut https://oh-so.com/de/legal/imprint ist die Gesellschaft im Amtsgericht Hamburg unter HRB 181942 eingetragen. Das bisherige Repository liegt im persönlichen Konto. | Neues privates Repository OH-SO-Digital/koenigsblau angelegt. |
| 2026-12-30 | PO | Frage | Lassen sich Updates einfach installieren und die Nutzung datensparsam messen? | AC-10 und AC-11 |
| 2026-12-30 | Codex, Entwicklung | Fund | Der Test mit Build 38 fand noch den bisherigen Rechteinhaber in den Finder-Informationen. | In Build 39 stimmen Impressum, NOTICE und Finder überein. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | GitHub zählt DMG, Versionsliste und ZIP getrennt. Keine Nutzerkennung und keine Telemetrie. | Privater Build hat keinen Feed. |
| 2026-12-30 | PO | Frage | Wie lassen sich Wartung und Update-Freigabe trennen? | Schritte und Mail-Abonnement in RELEASE.md dokumentiert. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-10 mit AppKit und AC-11 mit dem lokalen Schlüsselbund geprüft. | Private Builds blockieren den Feed. Sparkle bestätigt die signierte Versionsliste und die Signatur der ZIP-Datei für Build 39. Kein öffentlicher Rollout. |
| 2026-12-30 | Codex, Entwicklung | Fund | AC-9. In Build 39 öffnete das Impressum mit dem Fokus im Text bei Scrollposition 0,46. | Zum Öffnen auf den Anfang scrollen und „Schließen“ fokussieren. |
| 2026-12-30 | PO | Entscheidung | Beide Systemsprachen und beide Erscheinungsbilder inklusive Film und Signaturformular. | AC-12 und AC-13 |
| 2026-12-30 | Codex, Entwicklung | Fund | Build 40 hat keine Sprachressourcen. | Englisch ist Rückfallsprache, falls macOS keine der unterstützten Sprachen bevorzugt. |
| 2026-12-30 | Codex, Entwicklung | Entscheidung | Die Karte nutzt die Ansicht bei der Erstellung und lässt das Unterschriftsfeld weiß. | Die vier Filmvarianten zeigen Testfenster und ein nachgestelltes Kamerabeispiel ohne private Daten. |
| 2026-12-30 | PO | Entscheidung | GitHub-Beschreibung auf Englisch. | Beschreibung und Standard-README auf Englisch, deutsche Anleitung verlinkt. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-12 und AC-13 auf macOS mit de-AT, en-GB und fr geprüft. | Übersetzungen, Rückfallsprache, Karten mit weißem Feld, vier 54-Sekunden-Filme sowie beibehaltene Pause und Filmposition bestanden. |
| 2026-12-30 | Codex, Entwicklung | Fund | AC-9. Der modale Dialog verschob den Anfang erst nach der Zuweisung des Fokus. | Mit dem vollständigen AppKit-Dialog reproduziert. Startposition vor der Korrektur 307 Punkte, danach 0 Punkte. |
| 2026-12-30 | PO | Entscheidung | Das Infofenster soll auf das Königsblau-Repository verweisen. | AC-14 |
| 2026-12-30 | Codex, Entwicklung | Annahme | Ziel ist die Startseite des privaten OH-SO-Repositorys. | Die GitHub-Projektangaben und der vorbereitete Update-Kanal stimmen überein. Die Klickprüfung fängt nur den Browseraufruf im Test ab. |
| 2026-12-30 | Codex, Entwicklung | Fund | Im privaten Testpaket fehlt ein Notarisierungsticket. | Kein öffentlicher Release. Im Projekt ist keine eigene Cloudflare-Zone für Downloads und Updates konfiguriert. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-14 im deutschen und englischen Infodialog sowie AC-10 im Hauptfenster mit synthetischem Profil simuliert. | Zieladresse korrekt, kein automatischer Aufruf. |
| 2026-12-30 | PO | Entscheidung | Kurzer Einstiegsfilm auf Deutsch und Englisch. | AC-15 mit fiktivem PDF und schwarzer Beispielunterschrift. |
| 2026-12-30 | Codex, Entwicklung | Annahme | Die erste Einrichtung spielt den Film einmal ab. Bei bestehendem Profil und reduzierter Bewegung startet er nur auf Wunsch. | Die Menüaktion erlaubt jederzeit die Wiederholung. Die Tests verwenden getrennte Einstellungen und lokale Videos. |
| 2026-12-30 | Codex, Entwicklung | Fund | Der Sprachtest erkannte beide Filme. Beim echten Wechsel im Testfenster blieb die bisherige Datei aktiv. | Der Kurzfilm folgt jetzt direkt dem Erscheinungsbild der laufenden macOS-App. |
| 2026-12-30 | Codex, Entwicklung | Antwort | AC-15 bei beiden Sprachen mit echter Wiedergabe und separaten Testeinstellungen geprüft. | Vier lokale Filme mit Testgrafik, je 12,5 Sekunden. Die ausführliche Anleitung bleibt separat. |
| 2026-12-30 | Codex, Entwicklung | Fund | In den drei farbigen Testkopien blieben die Angaben zu Autor, Titel und Betreff erhalten. | Beide Anleitungen weisen auf die Prüfung vor dem Teilen hin. |
| 2026-12-30 | PO | Entscheidung | Offene Punkte der Prüfung zu Build 44 schließen und notarisiertes DMG liefern. | Repository privat halten. |
| 2026-12-30 | Codex, Entwicklung | Annahme | Der bestehende Standardbranch bleibt bestehen. | Factory und die beiden automatischen Prüfläufe werden daran ausgerichtet. |
| 2026-12-30 | Codex, Entwicklung | Antwort | Die ersten GitHub-Prüfungen auf dem privaten Standardbranch bestanden. | Die Vorgaben für weitere Änderungen werden gesondert geprüft. |
| 2026-12-30 | Codex, Entwicklung | Fund | Die Sandbox erlaubt mitunter keine neue Datei neben einem übergebenen PDF. | Die App fragt im Stapel einmal pro Quellordner nach dem Ziel und speichert keine dauerhafte Berechtigung. |
| 2026-12-30 | Codex, Entwicklung | Antwort | Dokumenteigenschaften und XMP auf Dokumentebene werden entfernt. | Anleitungen nennen verbleibende persönliche Informationen in Inhalt, Kommentaren und Anhängen. |
| 2026-12-30 | Codex, Entwicklung | Antwort | Das klassische App-Symbol ist Teil des Projekts. | Der Build benötigt dafür keine lokale Installation mehr. |
