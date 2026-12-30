# Eine neue Version von Königsblau bereitstellen

## Wann erscheint eine Meldung?

Änderungen an Dateien, Commits, Merges, Tags und gespeicherte Release-Entwürfe ändern den Update-Kanal nicht. Für reine Wartungsarbeiten genügt ein normaler Push. Vorabversionen als „Pre-release“ kennzeichnen. Ein reguläres Release kann GitHub automatisch zur neuesten Version machen, selbst wenn man „Latest“ nicht ausdrücklich auswählt.

Die öffentliche App fragt nur [die aktuelle Versionsliste](https://github.com/OH-SO-Digital/koenigsblau/releases/latest/download/appcast.xml) ab. GitHub bestimmt, welches Release „Latest“ ist. Sparkle vergleicht die signierte Buildnummer mit der installierten. Bei Build 39 erscheint für Build 39 kein Hinweis. Build 40 wird beim nächsten erfolgreichen Check angeboten, wenn er für den Mac geeignet ist. Eine Versionsliste im Quellcode wirkt sich darauf nicht aus.

## Private Tests

Ein normaler Build enthält keine Feed-Adresse. Sparkle startet deshalb nicht. „Nach Updates suchen …“ erklärt die manuelle Installation. Das DMG bleibt lokal oder in einem privaten Release für Personen mit Lesezugriff. Wer diesen Build verwendet, installiert die erste öffentliche Version einmal per DMG.

## Öffentliche Updates

1. In src/Info.plist die Buildnummer CFBundleVersion erhöhen, auch bei einer Korrektur derselben Version. Die sichtbare Version steht in CFBundleShortVersionString.
2. Den geprüften Stand verwenden. Für die öffentliche Konfiguration im selben Terminal ausführen

       export PUBLIC_UPDATES=1
       bash scripts/build.sh
       bash scripts/test.sh

3. SIGN_IDENTITY und NOTARY_PROFILE lokal bereitstellen und mit `bash scripts/release.sh "<App-Ordner>"` den in der letzten Build-Zeile ausgegebenen Ordner verarbeiten. Der Build verwendet den lokalen Sparkle-Schlüsselbund-Eintrag OH-SO-Digital.koenigsblau. Beim Wechsel des Release-Macs den Schlüssel über die verantwortliche Person sicher übertragen. Nie in das Projekt kopieren oder durch einen neuen Schlüssel ersetzen.
4. Das Skript prüft Apple-Signatur und Notarisierung von App und DMG. Es erzeugt aus der App mit angeheftetem Notarisierungsticket das Update-ZIP und prüft die Sparkle-Signaturen der Versionsliste und des Archivs. Bei einem Fehler nichts hochladen.
5. Im [GitHub-Release-Bereich](https://github.com/OH-SO-Digital/koenigsblau/releases) einen Entwurf für genau den geprüften Commit anlegen. Den vom Skript ausgegebenen Tag übernehmen, zum Beispiel `v2.3-39`. Drei Dateien aus dem neuen release-Ordner mit unveränderten Namen hinzufügen.

   | Datei | Verwendung |
   | --- | --- |
   | Koenigsblau-2.3-39.dmg | Installation per Hand |
   | updates/Koenigsblau-2.3-39-update.zip | Installation durch Sparkle |
   | updates/appcast.xml | Signierte Versionsliste |

   App.zip dient ausschließlich der Notarisierung und bleibt lokal. Weder die XML-Datei noch die Pakete nach dem Signieren verändern.
6. Erst nach öffentlicher Freigabe und Prüfung des Downloads unter „Releases“ → „Draft a new release“ mit „Set as the latest release“ und „Publish release“ freigeben. Beim privaten Repository ist der Feed ohne Anmeldung gesperrt. Die App enthält keine GitHub-Zugangsdaten. Vom Vorgänger aus „Nach Updates suchen …“ testen, Installation bestätigen und nach dem Neustart die Buildnummer unter „Über Königsblau“ kontrollieren. Alte Versionen und Dateien unter ihren bisherigen URLs belassen.

## Was Nutzer sehen

Sparkle fragt beim zweiten Start der öffentlichen Version nach der automatischen Suche. Wer zustimmt, erhält bei laufender App ungefähr einmal täglich eine Prüfung. Die Einstellung lässt sich im App-Menü ändern. „Nach Updates suchen …“ funktioniert auch manuell. Übliche Updates erscheinen in der Titelleiste als „Update verfügbar“. Sparkle zeigt die Version und bietet Installation und Neustart an. Bei kritischen Updates kann direkt ein Dialog erscheinen. Laufende PDF-Verarbeitung blockiert das Beenden.

Es gibt keinen Mailversand durch die App. Wer ein GitHub-Konto hat, kann im Repository unter „Watch“ → „Custom“ → „Releases“ Veröffentlichungen abonnieren und in GitHub E-Mail-Benachrichtigungen aktivieren.

## Abrufe auswerten

`bash scripts/downloads.sh` liest vorhandene GitHub-Zähler pro regulärem Release aus. Ein Abruf der Versionsliste entspricht einer Anfrage, ein ZIP-Abruf einem angeforderten Update. Auch wiederholte, automatisierte und manuelle Abrufe können gezählt werden. Daraus lassen sich weder abgeschlossene Installationen noch einzelne Menschen oder aktive Nutzer ableiten. Die App versendet keine Nutzungsereignisse.
