# Prüfläufe

## AC-14 · 30.12.2026

- Rot auf Build 42. Die Lokalisierungsprüfung findet keinen deutschen Link. Der isolierte AppKit-Test zählt in beiden Erscheinungsbildern null Links im Dialog.
- Grün auf Build 43. Das Infofenster öffnet genau die verlangte Adresse bei einem Klick. Im Test wurde der Aufruf am Übergang an den Browser abgefangen. Deutsch und Englisch, jeweils hell und dunkel.
- Grün mit bash scripts/build.sh und bash scripts/test.sh. Die Tests für den privaten Update-Kanal und den Hinweis in der Titelleiste bestehen. Signaturen von DMG und eingebetteter App geprüft.
