# AC-30 · Königsblau 2.3, Build 54

- Rot auf Build 53. Der AppKit-Test fand den Papierkorb rechts oben und den Schalter am rechten Rand. Der Test in tests/onboarding.py meldete die fehlende Zuordnung der Taste zum linken Block.
- Grün auf Build 54. Mit PUBLIC_UPDATES=1 liefen bash scripts/build.sh und bash scripts/test.sh erfolgreich. Getrennte Flächen und Rückkehr zur vollen Breite ohne Kürzel wurden geprüft.
- Im isolierten AppKit-Fenster mit synthetischen Zeichen alle drei Farben auf Deutsch und Englisch, hell und dunkel, jeweils aus, an und wieder aus. Beide Texte und Zeichen waren im zugehörigen Block zentriert, der Schalter mittig unter seinem Text. Die Zentren der Ausrichtungsrahmen von Papierkorb und Schalter waren 22 Punkte über der Unterkante. Beide Klickziele waren erreichbar. Beim ausgeschalteten Schalter zeigte die Pixelmessung rechts Hellgrau oder im Dunkelmodus neutrales Dunkelgrau. Eingeschaltet stimmten die Hintergrundfarben überein.
- Test mit privater Zwischenablage und simulierten AppKit-Drops auf das gemeinsame Ziel. Beide Blöcke und die Lücke wurden geprüft. Vier künstliche PDFs ergaben vier Kopien und vier Seitenvorschauen. Die Originale blieben unverändert.
- Papierkorb im AppKit-Test angeklickt, Abbrechen und Löschen mit simulierten Dialogantworten geprüft. Die Profildaten blieben im Test ausschließlich im Arbeitsspeicher.
