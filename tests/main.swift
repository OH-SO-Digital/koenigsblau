import Foundation
import AppKit
import PDFKit
import AVFoundation

// A geometric test path, generated without any handwriting or external PDF.
func fixture(_ extra: String = "", page: String = "", parent: String = "",
             shape: String = "0 0 m 5 38 10 44 14 15 c 17 4 18 42 24 24 c 29 5 36 12 45 19 c 56 27 64 3 74 15 c 63 9 55 32 44 22 c 35 17 30 8 26 28 c 21 43 17 26 16 24 c 13 60 6 38 0 0 c h") -> Data {
    let path = "q /Cs1 cs 0 sc \(shape) f Q\n"
    let objects = [
        "<< /Type /Catalog /Pages 2 0 R \(extra) >>",
        "<< /Type /Pages \(parent) /Count 1 /Kids [3 0 R] >>",
        "<< /Type /Page \(page) /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << /ColorSpace << /Cs1 /DeviceGray >> >> /Contents 4 0 R >>",
        "<< /Length \(path.utf8.count) >>\nstream\n\(path)endstream"
    ]
    var pdf = "%PDF-1.4\n"
    var table = "xref\n0 5\n0000000000 65535 f \n"
    for (index,obj) in objects.enumerated() {
        table += String(format:"%010d 00000 n \n",pdf.utf8.count)
        pdf += "\(index+1) 0 obj\n\(obj)\nendobj\n"
    }
    return Data((pdf + table + "trailer\n<< /Size 5 /Root 1 0 R >>\nstartxref\n\(pdf.utf8.count)\n%%EOF\n").utf8)
}

let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
defer { try? FileManager.default.removeItem(at: dir) }
let url = dir.appendingPathComponent("Test.pdf")
try fixture("/ByteRange [0 10 20 30]").write(to:url)
do { _ = try Document(url); fatalError("ByteRange accepted") }
catch { precondition(error.localizedDescription.contains("digital signiert")) }
try fixture().write(to:url)
// AC-2. Use a private pasteboard so the user's clipboard stays untouched.
let board = NSPasteboard.withUniqueName()
let field = DropView()
var dropped = [URL]()
field.onDrop = { dropped.append(contentsOf: $0) }
precondition(board.writeObjects([dir.appendingPathComponent("Test.png") as NSURL]))
precondition(!field.acceptPDFs(from: board) && dropped.isEmpty)
board.clearContents()
precondition(board.writeObjects([url as NSURL]))
precondition(field.acceptPDFs(from: board) && dropped == [url])
board.releaseGlobally()
print("OK – PDF drop accepted, image rejected")
let doc = try Document(url)
do { _ = try doc.convert(url,profile:[]); fatalError("unknown profile") }
catch { precondition(error.localizedDescription.contains("Apple Vorschau")) }
var outputs = Set<Data>()
for (i,ink) in Ink.allCases.enumerated() {
    let (file,count) = try doc.convert(url,profile:doc.strokes[0].hashes,ink:ink)
    precondition(file.lastPathComponent == "Test_sig_blue" + (i == 0 ? "" : "_\(i+1)") + ".pdf" && count == 1)
    let out = try Data(contentsOf:file)
    let parsed = InkPDF(data:out)
    precondition(parsed.problem.isEmpty && parsed.streams != doc.pdf.streams)
    outputs.insert(parsed.streams[0])
}
let original = try Data(contentsOf:url)
precondition(outputs.count == 3 && original == fixture())
print("OK – digital signature guard, profile, colors, suffix, collisions, original")

// AC-5. Preview stores an upright signature sideways on a rotated PDF page.
// These paths use the same synthetic control points as the card, in page coordinates.
let sideways = "20 80 m 58 75 64 70 35 66 c 24 63 62 62 44 56 c 25 51 32 44 39 35 c 47 24 23 16 35 6 c 29 17 52 25 42 36 c 37 45 28 50 48 54 c 63 59 46 63 44 64 c 80 67 58 74 20 80 c h"
let rotatedURL = dir.appendingPathComponent("Rotated.pdf")
let learned = doc.strokes[0].hashes
for (page, parent, shape) in [
    ("/Rotate 270", "", sideways),
    ("", "/Rotate -90", sideways),
    ("/Rotate 90", "", "80 10 m 42 15 36 20 65 24 c 76 27 38 28 56 34 c 75 39 68 46 61 55 c 53 66 77 74 65 84 c 71 73 48 65 58 54 c 63 45 72 40 52 36 c 37 31 54 27 56 26 c 20 23 42 16 80 10 c h"),
    ("/Rotate 180", "", "120 70 m 115 32 110 26 106 55 c 103 66 102 28 96 46 c 91 65 84 58 75 51 c 64 43 56 67 46 55 c 57 61 65 38 76 48 c 85 53 90 62 94 42 c 99 27 103 44 104 46 c 107 10 114 32 120 70 c h")
] {
    let source = fixture(page:page, parent:parent, shape:shape)
    try source.write(to:rotatedURL)
    do {
        let (output, n) = try Document(rotatedURL).convert(rotatedURL, profile:learned)
        let colored = InkPDF(data:try Data(contentsOf:output))
        let bytes = try Data(contentsOf:rotatedURL)
        precondition(n == 1 && bytes == source)
        let content = String(decoding:colored.streams[0], as:UTF8.self)
            .split(whereSeparator: { $0.isWhitespace }).joined(separator:" ")
        precondition(content.contains(" rg \(shape) f "))
    } catch {
        print("AC-5 failed for \(page)\(parent) – \(error.localizedDescription)")
        exit(5)
    }
}
for (page, shape) in [("", sideways), ("/Rotate 270", sideways.replacingOccurrences(of:"58 75",with:"43 65"))] {
    let rejected = dir.appendingPathComponent("Unrelated.pdf")
    try fixture(page:page, shape:shape).write(to:rejected)
    do { _ = try Document(rejected).convert(rejected, profile:learned); fatalError("AC-5 unrelated signature") }
    catch { precondition(error.localizedDescription.contains("Signaturkarte")) }
    precondition(!FileManager.default.fileExists(atPath:dir.appendingPathComponent("Unrelated_sig_blue.pdf").path))
}
print("OK – AC-5 rotated pages, inherited rotation, original path and unrelated signature")

// AC-1. Local screencast without a microphone track.
let movieURL = URL(fileURLWithPath: "../Resources/Anleitung.mp4")
guard FileManager.default.fileExists(atPath: movieURL.path) else {
    print("AC-1 missing Anleitung.mp4")
    exit(1)
}
let movie = AVURLAsset(url: movieURL)
let (playable, tracks, duration) = try await movie.load(.isPlayable, .tracks, .duration)
precondition(playable && tracks.filter { $0.mediaType == .video }.count == 1)
precondition(!tracks.contains { $0.mediaType == .audio } && duration.seconds > 49)
let card = try Card.data()
let instructions = PDFDocument(data:card)?.string ?? ""
precondition(instructions.contains("„Unterschreiben“") && instructions.contains("„Markierungen“"))
precondition(instructions.contains("KÖNIGSBLAU") && instructions.contains("„Königsblau“"))
precondition(!instructions.contains("Markierungsleiste"))
try card.write(to:url)
do { _ = try Document(url); fatalError("empty card accepted") }
catch { precondition(error.localizedDescription.contains("Keine passende")) }
// AC-2. Legacy profiles do not contain a preview. A new one round-trips.
let stroke = doc.strokes[0]
let legacy = try StoredProfile.decode(JSONEncoder().encode(stroke.hashes))
precondition(legacy.preview == nil && legacy.hashes == stroke.hashes)
let current = try StoredProfile(stroke)
let restored = try StoredProfile.decode(JSONEncoder().encode(current))
precondition(restored.hashes == legacy.hashes && restored.image != nil)
print("OK – film, blank card, legacy and thumbnail profiles")

// AC-3. Never access a real keychain in the deletion test.
var removals = 0
let canceled = Profile.deleteIfConfirmed(.alertFirstButtonReturn, remove:{removals += 1})
precondition(!canceled && removals == 0)
let deleted = Profile.deleteIfConfirmed(.alertSecondButtonReturn, remove:{removals += 1})
precondition(deleted && removals == 1)
do {
    _ = try Profile.deleteIfConfirmed(.alertSecondButtonReturn, remove:{throw Problem("gesperrt")})
    fatalError("Deletion error ignored")
} catch {precondition(error.localizedDescription == "gesperrt")}
print("OK – cancel, confirmed deletion and keychain failure")

// AC-3. A successful API return must not hide a profile that is still present.
do {
    try Profile.checkDeletion(errSecSuccess, remaining: errSecSuccess)
    fatalError("Remaining profile ignored")
} catch { precondition(error.localizedDescription.contains("weiterhin")) }
try Profile.checkDeletion(errSecSuccess, remaining: errSecItemNotFound)
try Profile.checkDeletion(errSecItemNotFound, remaining: errSecItemNotFound)
do {
    try Profile.checkDeletion(errSecAuthFailed, remaining: errSecSuccess)
    fatalError("Keychain denial ignored")
} catch { precondition(error.localizedDescription.contains(String(errSecAuthFailed))) }
