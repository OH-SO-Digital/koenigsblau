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
assert "drop.signatureBlock.addSubview(resetButton)" in main and '"trash"' in main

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
    assert "stampSwitch.state = .off" in main and "drop.setInitials(visible: hasInitials" in main
    assert "let addInitials = stampSwitch.state == .on" in main
    assert "initials: profile.initials, addInitials: addInitials" in main


def test_ac25_optional_tinted_preview():
    assert "Signaturkarte bearbeiten" in main
    assert "profile?.initialsImage(in: ink, active: stampSwitch.state == .on)" in main
    assert "initialsBlock.isHidden = !visible" in (src / "DropView.swift").read_text()


test_ac21_card_switch()
test_ac22_confirm_current_card_only()
test_ac23_remove_initials_only_after_confirmation()
test_ac24_optional_page_stamp()
test_ac25_optional_tinted_preview()


def test_ac27_one_automatic_card():
    """AC-27: user never manages a file to enroll a signature or initials."""
    opening = main[main.index("@objc func openCard()"):main.index("func checkCard()")]
    assert "NSSavePanel" not in opening and "NSOpenPanel" not in opening, "AC-27: unexpected file dialog"
    assert "Gespeicherte Karte auswählen" not in main + guide
    assert "importCard" not in main and "Als Kopie gesichert?" not in guide
    assert opening.index("if card == nil") < opening.index("Card.create(") < opening.index("NSWorkspace.shared.open([session.url]")
    assert "configuration.addsToRecentItems = false" in opening


test_ac27_one_automatic_card()


def test_ac28_initials_control():
    """AC-28: concise bilingual label and switch at the right of the drop area."""
    assert 'L("Kürzel ergänzen")' in main, "AC-28: shorten the initials label"
    for lang, label in (("de", "Kürzel ergänzen"), ("en", "Add initials")):
        strings = src.parent / "Resources" / f"{lang}.lproj" / "Localizable.strings"
        assert f'"Kürzel ergänzen" = "{label}";' in strings.read_text()


def test_ac30_separate_blocks():
    """AC-30: the drop prompt and the switch are centered within their own block."""
    for control, area in (("dropTitle", "signatureBlock"), ("stampSwitch", "initialsBlock")):
        assert f"{control}.centerXAnchor.constraint(equalTo: drop.{area}.centerXAnchor)" in main
    assert "resetButton.leadingAnchor.constraint(equalTo: drop.signatureBlock.leadingAnchor" in main


def test_ac31_ink_alignment():
    """AC-31: top-left trash, aligned previews with only the switch below the initials."""
    assert "resetButton.centerYAnchor.constraint(equalTo: drop.signatureBlock.topAnchor" in main
    assert 'stampLabel' not in main
    assert 'stampSwitch.setAccessibilityLabel(L("Kürzel ergänzen"))' in main
    assert "stampSwitch.centerYAnchor.constraint(equalTo: dropTitle.centerYAnchor)" in main
    assert "initialsImage.bottomAnchor.constraint(equalTo: previewImage.bottomAnchor)" in main
    assert "dropHint.centerYAnchor.constraint(equalTo: drop.signatureBlock.bottomAnchor" in main


test_ac28_initials_control()
test_ac30_separate_blocks()
test_ac31_ink_alignment()
