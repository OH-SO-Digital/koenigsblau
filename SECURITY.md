# Umgang mit Dokumenten

Die App verarbeitet Dokumente lokal. Sie speichert die Farbwahl in den Einstellungen und nach Bestätigung Vergleichswerte und ein kleines transparentes PNG der Unterschrift im lokalen Schlüsselbund ohne Synchronisierung. Für bestätigte Kürzel gelten dieselben Regeln im selben Profil. Die Vorschaubilder und die Miniaturen eingefärbter PDF-Seiten sind im Fenster sichtbar und können bei Bildschirmfreigaben oder Screenshots erfasst werden. Die App lädt die Seitenvorschau aus der lokal gespeicherten Kopie und legt dafür keine separaten Bilddateien an.

Unter „Signaturkarte bearbeiten …“ entfernt „Kürzel löschen“ nach Bestätigung nur das Kürzel. Das Vorschaubild und die Vergleichswerte der Unterschrift bleiben erhalten. Über den Papierkorb entfernt Königsblau nach „Wirklich löschen?“ den gesamten lokalen Profileintrag und prüft das Ergebnis. Verweigert macOS das Löschen mit Fehler −25244, versucht die App, den gesamten Inhalt desselben Eintrags durch den JSON-Wert `null` zu ersetzen. Sie liest den Inhalt zur Kontrolle zurück. In diesem Fall kann ein Eintrag ohne Vorschaubild und Vergleichswerte zurückbleiben. Bei einem Fehlschlag bleibt das Profil in der App sichtbar. Die Unterschrift in Apple Vorschau und vorhandene PDFs bleiben unverändert.

Die vollständige Unterschrift kann nur eingefärbt werden. Nach Einschalten des separaten Schalters nutzt die App das lokale Bild des Kürzels als Druckmaske auf geeigneten Seiten, auch in unsignierten Dokumenten. Die Einstellung gilt für die aktuelle Sitzung. Die Felderkennung ist keine Identitätsprüfung. Vor dem Teilen die Kopien kontrollieren. Die Signaturkarte enthält nach dem Speichern in Vorschau die eingefügten Zeichen. Sie bleibt im gewählten Ordner. Nach der Einrichtung die Karte und etwaige Kopien bei Bedarf selbst löschen. Die App speichert keine Zugriffsrechte für spätere Sitzungen. Cloud-Ordner können Ein- und Ausgabedateien synchronisieren.

Nur vertrauenswürdige PDFs verwenden. Der signierte private Build läuft in der App Sandbox mit Lese- und Schreibzugriff auf ausgewählte Dateien. Fehlt der Schreibzugriff für eine Kopie, fragt die App im laufenden Stapel einmal pro Quellordner nach dem Ziel. Sie speichert keine dauerhaften Ordnerfreigaben. Neue PDF-Kopien haben die Dateirechte 0600, sofern das Dateisystem diese unterstützt. Die Prüfungen auf Verschlüsselung und digitale Signaturen ersetzen keine Signaturvalidierung. Dateien mit erkannten digitalen Signaturen werden übersprungen.

Die App entfernt das Info-Verzeichnis und die XMP-Metadaten auf Dokumentebene aus neuen Kopien und der leeren Signaturkarte. Inhalte, Kommentare, Anhänge und weitere objektspezifische Angaben können Personen identifizieren. Vor dem Teilen prüfen. Für die Archivierung das Original aufbewahren, da nach der Änderung die PDF/A-Konformität nicht garantiert ist.

Das Profil liegt im lokalen, dateibasierten macOS-Schlüsselbund. Für den Zugriff gelten dessen Sperrzustand und Zugriffskontrollen. Eine Bildschirmsperre allein garantiert keine Sperrung dieses Schlüsselbunds.

Sicherheitshinweise vertraulich an den Repository-Inhaber richten. Ausschließlich synthetische Beispiele verwenden. Keine Originaldokumente, Unterschriften, Schlüssel, Profile oder personenbezogenen Logs in Issues, Git oder Build-Artefakte übernehmen.

## Software-Updates

Private Builds enthalten keine Feed-Adresse und starten Sparkle nicht. Öffentliche Builds erlauben eine manuelle und nach Zustimmung eine tägliche Update-Suche über GitHub Releases. GitHub erhält dabei technische Verbindungsdaten wie die IP-Adresse. Die App sendet kein Systemprofil und enthält weder Zugangsdaten noch Tracking-IDs. Dokumente, Dateinamen, Schlüsselbundprofile und Signaturen werden nicht übermittelt.

Der öffentliche Prüfschlüssel liegt in der App. Der private Sparkle-Schlüssel bleibt im Schlüsselbund des Release-Macs. Sparkle prüft die Signatur der Versionsliste, die Bundle-ID und die Signatur des Archivs vor dem Entpacken. Das Release-Skript signiert die eingebetteten Komponenten, die App und das DMG und prüft beide Notarisierungstickets. [Ablauf und Grenzen der Abrufzahlen](RELEASE.md).
