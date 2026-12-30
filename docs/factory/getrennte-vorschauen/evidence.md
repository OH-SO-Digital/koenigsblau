# AC-30 · Königsblau 2.3, Build 54

- Rot auf Build 53. Der AppKit-Test fand den Papierkorb rechts oben und den Schalter am rechten Rand. Der Test in tests/onboarding.py meldete die fehlende Zuordnung der Taste zum linken Block.
- Grün auf Build 54. Mit PUBLIC_UPDATES=1 liefen bash scripts/build.sh und bash scripts/test.sh erfolgreich. Getrennte Flächen und Rückkehr zur vollen Breite ohne Kürzel wurden geprüft.
- Im isolierten AppKit-Fenster mit synthetischen Zeichen alle drei Farben auf Deutsch und Englisch, hell und dunkel, jeweils aus, an und wieder aus. Beide Texte und Zeichen waren im zugehörigen Block zentriert, der Schalter mittig unter seinem Text. Die Zentren der Ausrichtungsrahmen von Papierkorb und Schalter waren 22 Punkte über der Unterkante. Beide Klickziele waren erreichbar. Beim ausgeschalteten Schalter zeigte die Pixelmessung rechts Hellgrau oder im Dunkelmodus neutrales Dunkelgrau. Eingeschaltet stimmten die Hintergrundfarben überein.
- Test mit privater Zwischenablage und simulierten AppKit-Drops auf das gemeinsame Ziel. Beide Blöcke und die Lücke wurden geprüft. Vier künstliche PDFs ergaben vier Kopien und vier Seitenvorschauen. Die Originale blieben unverändert.
- Papierkorb im AppKit-Test angeklickt, Abbrechen und Löschen mit simulierten Dialogantworten geprüft. Die Profildaten blieben im Test ausschließlich im Arbeitsspeicher.

# AC-31 · Königsblau 2.3, Build 55

- Rot vor der Änderung. Der Test in tests/onboarding.py fand noch die sichtbare Beschriftung. Der Swift-Test für zwei unterschiedlich gepolsterte Bilder konnte die neue Vorschaufunktion noch nicht aufrufen.
- Grün nach der Änderung. Mit PUBLIC_UPDATES=1 liefen bash scripts/build.sh und bash scripts/test.sh erfolgreich. Zwei künstliche Formen mit 2 und 23 Punkten Rand stehen auf derselben Grundlinie.
- Das isolierte AppKit-Fenster zeigte in Deutsch und Englisch bei beiden Systemdarstellungen und allen drei Tintenfarben unter dem Kürzel nur den Schalter. Der zugängliche Name blieb erhalten. Im Bildvergleich lagen die unteren Tintenkanten bei 2× Auflösung höchstens einen Bildpixel auseinander. Ohne Kürzel füllt die linke Fläche die Breite wieder aus.
- Beide Blöcke und der Zwischenraum nahmen Dateien an. Zwei simulierte Ablagen mit vier künstlichen PDFs erzeugten vier farbige Kopien und vier Seitenvorschauen. Die Originale blieben unverändert. Der Papierkorb oben links erlaubte im simulierten Profilspeicher sowohl Abbrechen als auch Löschen.

# AC-32 · Königsblau 2.3, Build 56

- Rot auf Build 55. testAC32DragBorders verglich die gezeichneten Kanten vor und während einer simulierten PDF-Ablage. Der Rahmen des ausgeschalteten Kürzels änderte sich.
- Grün auf Build 56. Der Test prüft beide Schalterstellungen und die Rückkehr zum Ausgangszustand nach dem Verlassen der Fläche. Mit PUBLIC_UPDATES=1 liefen bash scripts/build.sh und bash scripts/test.sh erfolgreich.
- Im AppKit-Fenster blieben alle vier Kanten des deaktivierten Feldes beim Ziehen im hellen und dunklen Modus pixelgleich. Nach dem Abklingen der Schalteranimation stimmte auch der gesamte inaktive Block überein. Aktiv wurden beide Rahmen hervorgehoben. Vier künstliche Eingabedateien ergaben vier Kopien und vier Seitenvorschauen bei unveränderten Originalen.
