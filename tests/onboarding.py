"""AC-1: Keep the primary action between opening and signing instructions."""
from pathlib import Path

src = Path(__file__).resolve().parents[1] / "src"
guide = (src / "Guide.swift").read_text()
assert "Zurück zur Signaturkarte" not in guide + (src / "main.swift").read_text()
labels = ["Signaturkarte in Vorschau öffnen", 'Button("Signaturkarte öffnen"', "Unterschrift auswählen, einsetzen und bestätigen"]
positions = [guide.index(label) for label in labels]
assert positions == sorted(positions)

# AC-2: The drop target contains the trash button and precedes film help.
main = (src / "main.swift").read_text()
assert "PDFs auswählen" not in main and "Im Finder zeigen" not in main
assert main.index("stack.addArrangedSubview(drop)") < main.index("Probleme?")
assert "drop.addSubview(resetButton)" in main and '"trash"' in main

# AC-3: Visible product name and executable must agree across builds.
import plistlib
info = plistlib.loads((src / "Info.plist").read_bytes())
assert info["CFBundleDisplayName"] == info["CFBundleName"] == "Königsblau"
assert info["CFBundleExecutable"] == "Koenigsblau"
assert 'window.title = "Königsblau"' in main

# AC-4: Idle mode has no status caption. Processing and results still have one.
assert '"Bereit"' not in main, "AC-4 – remove the idle caption"
assert "Probleme?" in main and "Hier noch mal der Anleitungsfilm" in main
assert "Verarbeitung läuft" in main and "Keine Kopie erstellt" in main

# AC-6 / AC-7: Page previews and a multi-file drop are discoverable.
assert "Ein oder mehrere PDFs hierher ziehen" in main, "AC-7 – mention batch input in the drop target"
assert "Seite vergrößern" in (src / "ResultPages.swift").read_text(), "AC-6 – expose the page preview"

# Check the UI wiring here. tests/main.swift exercises the actual PDF and profile operations.
def test_ac21_card_switch():
    assert "var includeInitials = false" in guide
    assert "Toggle(isOn: $state.includeInitials)" in guide and ".toggleStyle(.switch)" in guide
    assert "includeInitials: setupState.includeInitials" in main


def test_ac22_confirm_current_card_only():
    start = main.index("try Card.enroll(snapshot,")
    assert main.index("guard let snapshot = card?.snapshot") < start
    confirm = main.index("guard panel.runModal() == .alertFirstButtonReturn", start)
    assert confirm < main.index("try Card.validateSnapshot(snapshot, at: first)", confirm) < main.index("try Profile.save(proposed)", start)


def test_ac23_remove_initials_only_after_confirmation():
    start = main.index("private func removeInitials()")
    confirm = main.index("guard alert.runModal() == .alertSecondButtonReturn", start)
    assert confirm < main.index("saved.initials = nil", start) < main.index("try Profile.save(saved)", start)


def test_ac24_optional_page_stamp():
    assert 'Text(caption)' in (src / "ResultPages.swift").read_text()
    assert "let stampSwitch = NSSwitch()" in main
    assert "stampSwitch.state = .off" in main and "stampRow.isHidden = !hasInitials" in main
    assert "let addInitials = stampSwitch.state == .on" in main
    assert "initials: profile.initials, addInitials: addInitials" in main


def test_ac25_optional_tinted_preview():
    assert "Signaturkarte bearbeiten" in main
    assert "initialsImage.image = profile?.initialsImage(in: ink)" in main
    assert "initialsImage.isHidden = !hasInitials" in main and "separator.isHidden = !hasInitials" in main


test_ac21_card_switch()
test_ac22_confirm_current_card_only()
test_ac23_remove_initials_only_after_confirmation()
test_ac24_optional_page_stamp()
test_ac25_optional_tinted_preview()


def test_ac26_preview_save_destination():
    """AC-26: Preview duplicates cards inside the application container."""
    creation = main[main.index("@objc func openCard()"):main.index("func checkCard()")]
    assert "NSSavePanel()" in creation, "AC-26: choose a writable PDF before launching Preview"
    assert creation.index("NSSavePanel()") < creation.index("Card.create(at:") < creation.index("NSWorkspace.shared.open(")
    assert "Card.discard(" not in main, "AC-26: never remove the user's PDF"
    assert "Gespeicherte Karte auswählen …" in guide
    assert "NSOpenPanel()" in main[main.index("func importCard()"):main.index("func checkCard()")]


test_ac26_preview_save_destination()
