import Foundation
import AppKit
import PDFKit
import AVFoundation

// AC-12 / AC-13. Run in an isolated app bundle so macOS resolves the real resources.
if CommandLine.arguments.contains("--locale-test") {
    let language = CommandLine.arguments[1]
    let english = language == "en"
    precondition(Ink.royal.title == (english ? "Royal Blue" : "Königsblau"))
    precondition(L("Seite %ld von %ld", 2, 3) == (english ? "Page 2 of 3" : "Seite 2 von 3"))
    precondition(L("Unterschrift löschen") == (english ? "Delete signature" : "Unterschrift löschen"))
    let legal = Bundle.main.url(forResource: "Impressum", withExtension: "txt")!
    let legalText = try String(contentsOf: legal, encoding: .utf8)
    precondition(legalText.contains(english ? "Managing directors" : "Geschäftsführung"))
    // AC-15. Always use an isolated domain, including the profile and Reduce Motion cases.
    for (profile, reduced) in [(false, false), (true, false), (false, true)] {
        let suite = "org.example.Intro." + UUID().uuidString
        let settings = UserDefaults(suiteName: suite)!
        defer { settings.removePersistentDomain(forName: suite) }
        precondition(IntroFilm.takeFirstLaunch(defaults: settings, hasProfile: profile, reduceMotion: reduced) == (!profile && !reduced))
        precondition(!IntroFilm.takeFirstLaunch(defaults: settings, hasProfile: false, reduceMotion: false))
    }
    precondition(L("Kurzfilm ansehen") == (english ? "Watch the intro" : "Kurzfilm ansehen"))
    precondition(L("Überspringen") == (english ? "Skip" : "Überspringen"))
    let player = AVPlayer()
    let mark = CMTime(seconds: 25, preferredTimescale: 600)
    for dark in [false,true] {
        let intro = IntroFilm.url(dark: dark)!
        precondition(intro.path.contains("/\(language).lproj/"))
        precondition(intro.lastPathComponent == (dark ? "Intro-Dark.mp4" : "Intro.mp4"))
        let clip = AVURLAsset(url: intro)
        let (playableIntro, durationIntro, tracksIntro) = try await clip.load(.isPlayable, .duration, .tracks)
        precondition(playableIntro && (10...15).contains(durationIntro.seconds))
        precondition(tracksIntro.count == 1 && tracksIntro.first?.mediaType == .video)
        print("OK – AC-15 \(language) \(intro.lastPathComponent) \(durationIntro.seconds)s, first launch and replay labels")
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let session = try Card.create(darkMode: dark, home: folder)
        defer { withExtendedLifetime(session) {} }
        let file = session.url
        precondition(file.lastPathComponent == "Signaturkarte.pdf")
        let document = PDFDocument(url: file)!
        let page = document.page(at: 0)!
        precondition(page.string!.contains(english ? "Your signature card" : "Deine Signaturkarte"))
        precondition(page.string!.contains(english ? "Camera" : "Kamera"))
        let thumb = withExtendedLifetime(document) {
            page.thumbnail(of: NSSize(width:440,height:282), for: .mediaBox)
        }
        let pixels = NSBitmapImageRep(data:thumb.tiffRepresentation!)!
        let corner = pixels.colorAt(x:12, y:12)!.usingColorSpace(.sRGB)!
        let field = pixels.colorAt(x:pixels.pixelsWide/2, y:pixels.pixelsHigh/2)!.usingColorSpace(.sRGB)!
        precondition((corner.redComponent < 0.5) == dark && field.redComponent > 0.94)
        // AC-21. Check disabled and enabled field backgrounds in both appearances.
        precondition(page.string!.contains(english ? "Initials":"Kürzel"))
        let disabled=pixels.colorAt(x: pixels.pixelsWide*80/100,y:pixels.pixelsHigh*56/100)!.usingColorSpace(.sRGB)!
        let enabledCard=try Card.data(darkMode:dark,includeInitials:true)
        let enabledDoc=PDFDocument(data:enabledCard)!
        let enabledPage=enabledDoc.page(at:0)!
        let view=withExtendedLifetime(enabledDoc){ enabledPage.thumbnail(of:NSSize(width:440,height:282),for:.mediaBox) }
        let enabled=NSBitmapImageRep(data:view.tiffRepresentation!)!
        let white=enabled.colorAt(x:enabled.pixelsWide*80/100,y:enabled.pixelsHigh*56/100)!.usingColorSpace(.sRGB)!
        precondition(disabled.redComponent<0.97 && white.redComponent>0.99)
        let movie = Bundle.main.url(forResource: dark ? "Anleitung-Dark" : "Anleitung", withExtension: "mp4")!
        precondition(movie.path.contains("/\(language).lproj/"))
        MovieView.switchMovie(player, to: movie)
        let asset = player.currentItem!.asset as! AVURLAsset
        precondition(asset.url == movie)
        let (playable,tracks,duration) = try await asset.load(.isPlayable, .tracks, .duration)
        precondition(playable && tracks.count == 1 && tracks[0].mediaType == .video && abs(duration.seconds - 54) < 0.1)
        if !dark {
            let reached: Bool = await withCheckedContinuation { continuation in
                player.seek(to: mark, toleranceBefore: .zero, toleranceAfter: .zero) { continuation.resume(returning: $0) }
            }
            precondition(reached)
        } else {
            for _ in 0..<60 where abs(player.currentTime().seconds - 25) > 0.05 {
                try await Task.sleep(nanoseconds: 50_000_000)
            }
            precondition(abs(player.currentTime().seconds - 25) < 0.05 && player.rate == 0)
        }
    }
    print("OK – AC-12 / AC-13 \(language) menus, light/dark PDF, white signature field and both movies")
    exit(0)
}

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
    return makePDF(objects)
}

func makePDF(_ objects:[String], trailer: String = "") -> Data {
    var pdf = "%PDF-1.4\n"
    var table = "xref\n0 \(objects.count+1)\n0000000000 65535 f \n"
    for (index,obj) in objects.enumerated() {
        table += String(format:"%010d 00000 n \n",pdf.utf8.count)
        pdf += "\(index+1) 0 obj\n\(obj)\nendobj\n"
    }
    return Data((pdf + table + "trailer\n<< /Size \(objects.count+1) /Root 1 0 R \(trailer)>>\nstartxref\n\(pdf.utf8.count)\n%%EOF\n").utf8)
}

let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
defer { try? FileManager.default.removeItem(at: dir) }
let url = dir.appendingPathComponent("Test.pdf")
try fixture("/ByteRange [0 10 20 30]").write(to:url)
do { _ = try Document(url); fatalError("ByteRange accepted") }
catch { precondition(error.localizedDescription.contains("digital signiert")) }
try fixture().write(to:url)
// AC-29. A source may only supply a URL when the destination requests it.
final class TestDrag: NSObject, NSDraggingInfo {
    let draggingPasteboard: NSPasteboard
    init(_ board: NSPasteboard) { draggingPasteboard = board }
    var draggingDestinationWindow: NSWindow? { nil }
    var draggingSourceOperationMask: NSDragOperation = .copy
    let draggingLocation = NSPoint(x:12, y:12)
    let draggedImageLocation = NSPoint.zero
    var draggedImage: NSImage? { nil }
    var draggingSource: Any? { nil }
    var draggingSequenceNumber = 1
    func slideDraggedImage(to: NSPoint) {}
    var draggingFormation: NSDraggingFormation = .none
    var animatesToDestination = false
    var numberOfValidItemsForDrop = 0
    func enumerateDraggingItems(options: NSDraggingItemEnumerationOptions, for view: NSView?,
        classes: [AnyClass], searchOptions: [NSPasteboard.ReadingOptionKey: Any],
        using block: (NSDraggingItem, Int, UnsafeMutablePointer<ObjCBool>) -> Void) {}
    var springLoadingHighlight: NSSpringLoadingHighlight = .none
    func resetSpringLoading() {}
}

final class DeferredFile: NSObject, NSPasteboardItemDataProvider {
    var requests = 0
    let url: URL
    init(_ url: URL) { self.url = url }
    func pasteboard(_ pasteboard: NSPasteboard?, item: NSPasteboardItem, provideDataForType type: NSPasteboard.PasteboardType) {
        requests += 1
        item.setString(url.absoluteString, forType: type)
    }
}

func finishDrop() async {
    await withCheckedContinuation { done in DispatchQueue.main.async { done.resume() } }
}

// AC-2. Use a private pasteboard so the user's clipboard stays untouched.
let board = NSPasteboard.withUniqueName()
let field = DropView()
let drag = TestDrag(board)
var dropped = [URL]()
field.onDrop = { dropped.append(contentsOf: $0) }
precondition(board.writeObjects([dir.appendingPathComponent("Test.png") as NSURL]))
precondition(field.draggingEntered(drag).isEmpty && !field.performDragOperation(drag) && dropped.isEmpty)
board.clearContents()
precondition(board.writeObjects([url as NSURL]))
precondition(field.draggingEntered(drag) == .copy && field.performDragOperation(drag))
await finishDrop()
precondition(dropped == [url])
// AC-7. A single Finder drag can contain multiple PDF files and non-PDF items.
let multi = dir.appendingPathComponent("Mehrere.PDF")
let invalid = dir.appendingPathComponent("Leer.pdf")
try Data("%PDF-1.4".utf8).write(to:invalid)
board.clearContents()
dropped = []
precondition(board.writeObjects([dir.appendingPathComponent("Foto.jpg") as NSURL, url as NSURL, invalid as NSURL, multi as NSURL]))
precondition(field.draggingEntered(drag) == .copy && field.performDragOperation(drag))
await finishDrop()
precondition(dropped == [url,invalid,multi])
print("OK – AC-7 multi-file drop preserves order and filters images")

let later = DeferredFile(multi)
let lazyItem = NSPasteboardItem()
lazyItem.setDataProvider(later, forTypes: [.fileURL])
board.clearContents()
var hoverFiles = [URL]()
field.onDrop = { hoverFiles.append(contentsOf: $0) }
precondition(board.writeObjects([url as NSURL, lazyItem]))
precondition(field.draggingEntered(drag) == .copy)
precondition(later.requests == 0, "AC-29 hover requested the whole batch")
precondition(field.draggingUpdated(drag) == .copy && later.requests == 0)
field.draggingExited(drag)
precondition(field.draggingUpdated(drag).isEmpty && hoverFiles.isEmpty)
print("OK – AC-29 hover stops at first PDF, exit submits nothing")

precondition(field.draggingEntered(drag) == .copy && field.performDragOperation(drag))
precondition(hoverFiles.isEmpty, "AC-29: window work started before Finder got a reply")
board.clearContents() // The drag pasteboard is only valid during the drop.
await finishDrop()
precondition(later.requests > 0 && hoverFiles == [url, multi], "AC-29: deliver the complete selection once")
print("OK – AC-29 accepts URLs before returning and defers the callback")
board.releaseGlobally()
let passivePreview = SignaturePreview()
field.addSubview(passivePreview)
precondition(passivePreview.registeredDraggedTypes.isEmpty, "AC-29: the preview competes for PDF drags")
precondition(field.registeredDraggedTypes.contains(.fileURL))
print("OK – AC-29 only the field accepts drops")
print("OK – PDF drop accepted, image rejected")
// AC-30. A profile change must also restore the original full-width target.
func testAC30DropPanels() {
    let view = DropView(frame: NSRect(x: 0, y: 0, width: 564, height: 142))
    for visible in [true, false, true] {
        view.setInitials(visible: visible, active: false)
        view.layoutSubtreeIfNeeded()
        let left = view.signatureBlock.frame
        let right = view.initialsBlock.frame
        precondition(view.initialsBlock.isHidden == !visible)
        precondition(left.minX == 2 && left.maxX == (visible ? right.minX - 10 : view.bounds.maxX - 2))
        precondition(right.maxX == view.bounds.maxX - 2 && left.height == right.height)
        precondition(view.subviews.allSatisfy { $0.registeredDraggedTypes.isEmpty })
    }
}
testAC30DropPanels()
print("OK – AC-30 two blocks, one drop target and full width without initials")

// AC-31. Transparent margins must not change the baseline of the visible marks.
func inkBottomMargin(_ bottom: CGFloat, _ height: CGFloat) -> CGFloat {
    let source = NSImage(size: NSSize(width: 102, height: 66), flipped: false) { _ in
        NSColor.black.setFill()
        NSRect(x: 20, y: bottom, width: 62, height: height).fill()
        return true
    }
    let preview = SignaturePreview()
    preview.setPreview(source, alignInk: true)
    let bitmap = NSBitmapImageRep(data: preview.image!.tiffRepresentation!)!
    let last = (0..<bitmap.pixelsHigh).last {
        bitmap.colorAt(x: bitmap.pixelsWide / 2, y: $0)!.alphaComponent > 0.5
    }!
    return CGFloat(bitmap.pixelsHigh - last - 1) * 66 / CGFloat(bitmap.pixelsHigh)
}
let signatureMargin = inkBottomMargin(2, 62)
let initialsMargin = inkBottomMargin(23, 20)
precondition(abs(signatureMargin - initialsMargin) < 1 && signatureMargin > 0, "AC-31: visible ink baseline")
print("OK – AC-31 shared ink baseline despite different transparent margins")

// AC-32. Compare the rendered edges before and during a PDF drag.
func testAC32DragBorders() {
    let view = DropView(frame: NSRect(x: 0, y: 0, width: 564, height: 142))
    let pasteboard = NSPasteboard.withUniqueName()
    defer { pasteboard.releaseGlobally() }
    precondition(pasteboard.writeObjects([url as NSURL]))
    let info = TestDrag(pasteboard)
    func edges() -> (signature: [NSColor], initials: [NSColor]) {
        let image = NSImage(size: view.bounds.size, flipped: false) { rect in
            view.draw(rect)
            return true
        }
        let rep = NSBitmapImageRep(data: image.tiffRepresentation!)!
        func edge(_ block: NSView) -> [NSColor] {
            let x = Int(block.frame.minX * CGFloat(rep.pixelsWide) / view.bounds.width)
            return (x-1...x+1).map { rep.colorAt(x: $0, y: rep.pixelsHigh / 2)! }
        }
        return (edge(view.signatureBlock), edge(view.initialsBlock))
    }
    for active in [false, true] {
        view.setInitials(visible: true, active: active)
        view.layoutSubtreeIfNeeded()
        let idle = edges()
        precondition(view.draggingEntered(info) == .copy)
        let hover = edges()
        precondition(idle.signature != hover.signature, "AC-32: missing signature highlight")
        precondition((idle.initials != hover.initials) == active, "AC-32: only highlight enabled initials")
        view.draggingExited(info)
        precondition(edges() == idle, "AC-32: restore borders after drag exit")
    }
}
testAC32DragBorders()
print("OK – AC-32 PDF drag highlights active panels only")

// AC-17. The synthetic input carries both document properties and XMP.
let tagged = dir.appendingPathComponent("Source.pdf")
let xmp = "<x:xmpmeta xmlns:x='adobe:ns:meta/'>Synthetic-XMP</x:xmpmeta>"
let content = String(decoding: fixture(), as: UTF8.self).components(separatedBy: "4 0 obj\n")[1].components(separatedBy: "\nendobj")[0]
let taggedBytes = makePDF([
    "<< /Type /Catalog /Pages 2 0 R /Metadata 6 0 R >>",
    "<< /Type /Pages /Count 1 /Kids [3 0 R] >>",
    "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << /ColorSpace << /Cs1 /DeviceGray >> >> /Contents 4 0 R /Metadata 6 0 R >>",
    content,
    "<< /Author (Test Author) /Title (Test Title) /Subject (Test Subject) >>",
    "<< /Type /Metadata /Subtype /XML /Length \(xmp.utf8.count) >>\nstream\n\(xmp)\nendstream"
], trailer: "/Info 5 0 R ")
try taggedBytes.write(to: tagged)
func metadata(_ data: Data) -> [Bool] {
    let doc = CGPDFDocument(CGDataProvider(data: data as CFData)!)!
    return [doc.info != nil, CGPDFDictionaryGetStream(doc.catalog!, "Metadata", nil),
            CGPDFDictionaryGetStream(doc.page(at: 1)!.dictionary!, "Metadata", nil)]
}
precondition(metadata(taggedBytes) == [true,true,true])
let sourceWithMetadata = try Document(tagged)
for ink in Ink.allCases {
    let copy = try sourceWithMetadata.convert(tagged, profile: sourceWithMetadata.strokes[0].hashes, ink: ink)[0].file
    let permissions = try FileManager.default.attributesOfItem(atPath: copy.path)[.posixPermissions] as! NSNumber
    guard permissions.intValue & 0o077 == 0 else { print("AC-18: output is not owner-only"); exit(1) }
    let bytes = try Data(contentsOf: copy)
    guard metadata(bytes) == [false,false,false] else { print("AC-17: copy retained metadata"); exit(1) }
}
let taggedAfter = try Data(contentsOf: tagged)
precondition(taggedAfter == taggedBytes)
for dark in [false, true] {
    let data = try Card.data(darkMode: dark)
    precondition(metadata(data) == [false,false,false], "AC-17: card contains metadata")
}
print("OK – AC-17 document info, XMP, three inks, original, blank cards")
let doc = try Document(url)
do { _ = try doc.convert(url,profile:[]); fatalError("unknown profile") }
catch { precondition(error.localizedDescription.contains("Apple Vorschau")) }
var outputs = Set<Data>()
// AC-8. The first launch defaults to Royal Blue. Each subsequent launch
// respects only this user's last selection, with stable keys across updates.
func testInkPreference() {
    let name = "app.koenigsblau.test.ink." + UUID().uuidString
    let defaults = UserDefaults(suiteName:name)!
    defer { defaults.removePersistentDomain(forName:name) }
    precondition(Ink.saved(in:defaults) == .royal && defaults.object(forKey:"ink") == nil)
    for (code,shade) in [(1,Ink.ocean),(2,.midnight),(0,.royal)] {
        shade.save(in:defaults)
        let reopened = UserDefaults(suiteName:name)!
        precondition(reopened.object(forKey:"ink") as? Int == code && Ink.saved(in:reopened) == shade)
    }
    for invalid:Any in ["1","",57,-2] {
        defaults.set(invalid,forKey:"ink")
        precondition(Ink.saved(in:defaults) == .royal)
    }
}
testInkPreference()
print("OK – AC-8 first launch, previous ink, invalid value and all 3 saved choices")
// AC-8. Each ink has its own English filename and collision counter.
let expectedInks: [(Ink,String,[Int])] = [
    (.royal, "blue", [65,105,225]),
    (.ocean, "turquoise", [0,119,157]),
    (.midnight, "dark_blue", [39,64,97])
]
for (ink,name,expectedRGB) in expectedInks {
    let saved = try doc.convert(url,profile:doc.strokes[0].hashes,ink:ink)
    precondition(saved.count == 1 && saved[0].ink == ink)
    let file = saved[0].file, count = saved[0].signatures
    guard file.lastPathComponent == "Test_sig_\(name).pdf", count == 1 else {
        print("AC-8: expected Test_sig_\(name).pdf, got \(file.lastPathComponent)")
        exit(8)
    }
    let out = try Data(contentsOf:file)
    let parsed = InkPDF(data:out)
    precondition(parsed.problem.isEmpty && parsed.streams != doc.pdf.streams)
    let content = String(decoding:parsed.streams[0],as:UTF8.self)
    let expectedColor = expectedRGB.map {String(Double($0)/255)}.joined(separator:" ")
    precondition(content.contains("q \(expectedColor) rg "), "AC-8 wrong PDF ink")
    let duplicate = try doc.convert(url,profile:doc.strokes[0].hashes,ink:ink)
    precondition(duplicate[0].file.lastPathComponent == "Test_sig_\(name)_2.pdf")
    let unchanged = try Data(contentsOf:file)
    precondition(unchanged == out)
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
        let pages = try Document(rotatedURL).convert(rotatedURL, profile:learned)
        let output = pages[0].file, n = pages[0].signatures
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

// AC-6. Page 1 contains two matching streams. Page 3 reuses one of them.
// Neither page 2 nor the unrelated drawing on it may get a thumbnail.
func stream(_ text:String) -> String {
    "<< /Length \(text.utf8.count) >>\nstream\n\(text)endstream"
}
let marked = String(decoding:doc.pdf.streams[0],as:UTF8.self)
let pageHeader = "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] /Resources << /ColorSpace << /Cs1 /DeviceGray >> >> /Contents "
try makePDF([
    "<< /Type /Catalog /Pages 2 0 R >>",
    "<< /Type /Pages /Count 3 /Kids [3 0 R 4 0 R 5 0 R] >>",
    pageHeader + "[6 0 R 7 0 R] >>", pageHeader + "8 0 R >>", pageHeader + "6 0 R /Rotate 90 >>",
    stream(marked), stream("q 1 0 0 1 100 0 cm\n" + marked + "Q\n"), stream("0 g 10 10 20 20 re f\n")
]).write(to:multi)
let batch = dropped.map { input in Result {try Document(input).convert(input,profile:learned)} }
guard case .success = batch[0], case .failure = batch[1], case .success = batch[2] else {
    for item in batch {
        if case .failure(let error) = item { print("AC-7 failure",error.localizedDescription) }
        else { print("AC-7 success") }
    }
    exit(7)
}
let changed = try batch[2].get()
precondition(changed.map(\.number) == [1,3] && changed.map(\.signatures) == [2,1])
precondition(changed.allSatisfy { $0.total == 3 && $0.file.lastPathComponent == "Mehrere_sig_blue.pdf" })
for item in changed {
    guard let image = item.thumbnail(size: 240), let data = image.tiffRepresentation,
          let pixels = NSBitmapImageRep(data: data) else { fatalError("AC-6 missing thumbnail") }
    let blue = (0..<pixels.pixelsHigh).contains { y in
        (0..<pixels.pixelsWide).contains { x in
            guard let c = pixels.colorAt(x:x,y:y)?.usingColorSpace(.sRGB) else { return false }
            return c.alphaComponent > 0.5 && c.blueComponent - c.redComponent > 0.2
        }
    }
    precondition(blue, "AC-6 thumbnail should show blue ink from the output")
}
print("OK – AC-6 pages 1 and 3 only, blue thumbnails, repeated signatures grouped")
print("OK – AC-7 two successful files despite one invalid PDF")

// AC-1. Local screencast without a microphone track.
let movieURL = URL(fileURLWithPath: "../Resources/de.lproj/Anleitung.mp4")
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
guard instructions.contains("Kürzel") else {print("AC-21: initials field missing");exit(21)}
precondition(instructions.contains("„Unterschreiben“") && instructions.contains("„Markierungen“"))
precondition(instructions.contains("KÖNIGSBLAU") && instructions.contains("„Königsblau“"))
precondition(!instructions.contains("Markierungsleiste"))
try card.write(to:url)
do { _ = try Document(url).convert(url, profile:learned); fatalError("empty card accepted") }
catch { precondition(error.localizedDescription.contains("Keine passende")) }
// AC-2. Legacy profiles do not contain a preview. A new one round-trips.
let stroke = doc.strokes[0]
let legacy = try StoredProfile.decode(JSONEncoder().encode(stroke.hashes))
precondition(legacy.preview == nil && legacy.hashes == stroke.hashes)
let current = try StoredProfile(stroke)
let restored = try StoredProfile.decode(JSONEncoder().encode(current))
precondition(restored.hashes == legacy.hashes && restored.image != nil)
print("OK – film, blank card, legacy and thumbnail profiles")

// AC-8. An existing transparent profile can switch colors without a new enrollment.
let storedPreview = restored.preview
var previews = Set<Data>()
var outlines = Set<Data>()
for ink in Ink.allCases {
    guard let bytes = restored.image(in: ink)?.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: bytes) else { fatalError("AC-8 preview missing") }
    var mask = Data()
    for y in 0..<bitmap.pixelsHigh {
        for x in 0..<bitmap.pixelsWide {
            let alpha = bitmap.colorAt(x:x, y:y)?.alphaComponent ?? 0
            mask.append(alpha > 0.5 ? 1 : 0)
        }
    }
    precondition(mask.contains(0) && mask.contains(1))
    outlines.insert(mask)
    previews.insert(bytes)
    precondition(legacy.image(in: ink) == nil)
}
precondition(previews.count == 3 && outlines.count == 1 && restored.preview == storedPreview)
print("OK – AC-8 three inks, one transparent outline, original profile unchanged")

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

// AC-21 to AC-25. Synthetic Preview-style paths. Deliberately write the right mark first.
let shortMark = "0 0 m 3 15 8 19 11 4 c 17 9 21 24 25 4 c 28 20 29 15 33 12 c 37 6 38 22 42 15 c 40 5 35 2 30 5 c 20 3 9 7 0 0 c h"
let initialsStream = "q /Cs1 cs 0 sc \(shortMark) f Q\n"
let initialBox = "q 1.5 0 0 1.5 315 94 cm\n" + initialsStream + "Q\n"
let fullBox = "q 1 0 0 1 65 96 cm\n" + marked + "Q\n"
func sheet(_ contents:String, _ name:String) throws -> URL {
    let u=dir.appendingPathComponent(name+".pdf")
    let header=pageHeader.replacingOccurrences(of:"200 100",with:"440 282")
    try makePDF(["<< /Type /Catalog /Pages 2 0 R >>","<< /Type /Pages /Count 1 /Kids [3 0 R] >>",header+"4 0 R >>",stream(contents)]).write(to:u)
    return u
}
let bothCard=try sheet(initialBox+fullBox,"Double")
let fullCard=try sheet(fullBox,"Full")
let shortCard=try sheet(initialBox,"Initials")
let cardVersion=try Data(contentsOf:fullCard)
let signatureOnly=try Card.enroll(cardVersion,includeInitials:false,existing:nil)

// AC-26 / AC-27: one location for all setup modes, including atomic Preview saves.
func testAC27ManagedCard() throws {
    let folder = dir.appendingPathComponent(".koenigsblau", isDirectory: true)
    let destination = folder.appendingPathComponent("Signaturkarte.pdf")
    let userCopy = dir.appendingPathComponent("Signaturkarte Kopie.pdf")
    try cardVersion.write(to: userCopy)
    for useInitials in [false, true] {
        do {
            let session = try Card.create(includeInitials: useInitials, addingOnly: useInitials, home: dir)
            defer { withExtendedLifetime(session) {} }
            precondition(session.url == destination && !session.savedChanges())
            let items = try FileManager.default.contentsOfDirectory(atPath: folder.path)
            precondition(items == ["Signaturkarte.pdf"])
            let attrs = try FileManager.default.attributesOfItem(atPath: destination.path)
            precondition(attrs[.posixPermissions] as? Int == 0o600)
            do {
                _ = try Card.create(home: dir)
                fatalError("AC-27: a second session must not replace the active card")
            } catch is Problem {}
            let data = try Data(contentsOf: useInitials ? shortCard : fullCard)
            try data.write(to: destination, options: .atomic)
            precondition(!session.savedChanges() && session.savedChanges() && !session.savedChanges())
            let result = try Card.enroll(session.snapshot,includeInitials:useInitials,existing:useInitials ? signatureOnly : nil)
            precondition(result.hashes == signatureOnly.hashes && (result.initials != nil) == useInitials)
            try Card.validateSnapshot(data, at: destination)
        }
        precondition(!FileManager.default.fileExists(atPath: destination.path))
    }
    try Card.data().write(to: destination)
    do {
        let session = try Card.create(includeInitials: true,home: dir)
        precondition(session.url == destination)
    }
    try Data("unrelated".utf8).write(to: destination)
    do {
        _ = try Card.create(home: dir)
        fatalError("AC-27: unrelated file overwritten")
    } catch is Problem {}
    try Card.validateSnapshot(Data("unrelated".utf8), at: destination)
    try FileManager.default.removeItem(at: destination)
    try FileManager.default.createSymbolicLink(at: destination, withDestinationURL: userCopy)
    do {
        _ = try Card.create(home: dir)
        fatalError("AC-27: link followed")
    } catch is Problem {}
    try Card.validateSnapshot(cardVersion,at: userCopy)
    print("OK – AC-26 / AC-27 one automatic card, atomic save, initials, ownership, lock and cleanup")
}
try testAC27ManagedCard()
let changedCard=try sheet(fullBox,"Resaved")
try Data(contentsOf:bothCard).write(to:changedCard,options:.atomic)
do {
    try Card.validateSnapshot(cardVersion,at:changedCard)
    fatalError("AC-22 unconfirmed card accepted")
} catch { precondition(error is Problem) }
try cardVersion.write(to:changedCard,options:.atomic)
try Card.validateSnapshot(cardVersion,at:changedCard)
let dual=try Card.enroll(Data(contentsOf:bothCard),includeInitials:true,existing:nil)
let right=try Document(shortCard).strokes[0].hashes
precondition(dual.hashes==learned && dual.initials?.preview != nil && signatureOnly.initials==nil,"AC-22 spatial assignment")
for (u,enabled) in [(shortCard,false),(shortCard,true),(bothCard,false),(fullCard,true),
                    (try sheet(fullBox+fullBox,"TwoLeft"),true),
                    (try sheet("q 1 0 0 1 65 96 cm 0 0 30 10 re W n q /Cs1 cs 0 sc 0 0 m 10 0 20 0 30 0 c 40 0 50 0 60 0 c 60 3 60 7 60 10 c 40 10 20 10 0 10 c 0 7 0 3 0 0 c h f Q Q\n","HalfBar"),false),
                    (try sheet("q 65 96 20 60 re W n\n"+fullBox+"Q\n","Clipped"),false),
                    (try sheet(fullBox+"q 315 94 28 42 re W n\n"+initialBox+"Q\n","ClippedInitials"),true),
                    (try sheet(fullBox+"q 1 0 0 1 314 95 cm\n"+marked+"Q\n","Duplicate"),true),
                    (try sheet("q 1 0 0 1 250 96 cm\n"+marked+"Q\n","Crossing"),false)] {
    do { _=try Card.enroll(Data(contentsOf:u),includeInitials:enabled,existing:nil); fatalError("AC-22 ambiguous card accepted: \(u.lastPathComponent)") }
    catch { precondition(error is Problem) }
}
let extended=try Card.enroll(Data(contentsOf:shortCard),includeInitials:true,existing:signatureOnly)
let savedDual=try StoredProfile.decode(JSONEncoder().encode(extended))
precondition(savedDual.hashes==signatureOnly.hashes && savedDual.preview==signatureOnly.preview)
precondition(savedDual.initials?.hashes==right && savedDual.initials?.preview != nil)
let oldJSON=try JSONEncoder().encode(signatureOnly)
let oldDecoded=try StoredProfile.decode(oldJSON)
precondition(oldDecoded.initials==nil && oldDecoded.hashes==dual.hashes)
var removed=savedDual
removed.initials=nil
let clean=try StoredProfile.decode(JSONEncoder().encode(removed))
precondition(clean.initials==nil && clean.preview==signatureOnly.preview)
let initialsPreview=Set(Ink.allCases.compactMap {savedDual.initialsImage(in:$0)?.tiffRepresentation})
precondition(initialsPreview.count==3 && clean.initialsImage(in:.royal)==nil,"AC-25 preview follows ink")
print("OK – AC-22 / AC-23 / AC-25 positional fields, off, duplicates, add, remove and color")

func testAC28InactiveInitials() {
    let gray = savedDual.initialsImage(in: .royal, active: false)!.tiffRepresentation!
    for ink in Ink.allCases {
        precondition(savedDual.initialsImage(in: ink, active: false)?.tiffRepresentation == gray)
        precondition(savedDual.initialsImage(in: ink, active: true)?.tiffRepresentation != gray)
        precondition(clean.initialsImage(in: ink, active: false) == nil)
    }
    let pixels = NSBitmapImageRep(data: gray)!
    for y in 0..<pixels.pixelsHigh {
        for x in 0..<pixels.pixelsWide {
            guard let c = pixels.colorAt(x:x, y:y)?.usingColorSpace(.sRGB), c.alphaComponent > 0.95 else { continue }
            precondition(abs(c.redComponent - c.greenComponent) < 0.02 && abs(c.greenComponent - c.blueComponent) < 0.02)
            precondition((0.2...0.8).contains(c.redComponent))
            return
        }
    }
    fatalError("AC-28: inactive initials are blank")
}
testAC28InactiveInitials()
print("OK – AC-28 inactive initials stay gray for all inks")
let foreign=marked.replacingOccurrences(of:"5 38",with:"12 47")
// AC-24. A signature inside a shared graphics state must not consume the surrounding operators.
let grouped = marked.replacingOccurrences(of:"q /Cs1",with:"/Cs1").replacingOccurrences(of:"f Q",with:"f 0 sc")
let sharedURL=try sheet("q 1 0 0 1 65 96 cm\n"+grouped+initialsStream+"Q\n","Shared")
let shared=try Document(sharedURL)
precondition(shared.strokes.count==2 && shared.strokes[0].matches(learned),"AC-24 shared color space")
let sharedCopy=try shared.convert(sharedURL,profile:learned)[0]
let sharedOutput=try Document(sharedCopy.file)
precondition(sharedCopy.signatures==1 && sharedCopy.initials==0 && sharedOutput.strokes.count==1 && sharedOutput.strokes[0].matches(right))
precondition(String(decoding:sharedOutput.pdf.streams[0],as:UTF8.self).contains("0 sc\n"+initialsStream))
print("OK – AC-24 shared graphics state, second mark intact")

// The same content stream is shared by pages with different rotations and an inherited /Sig field.
let batchURL=dir.appendingPathComponent("BatchStamp.pdf")
let rootPages="<< /Type /Pages /Count 7 /Kids [3 0 R 4 0 R 5 0 R 6 0 R 7 0 R 8 0 R 9 0 R] >>"
let rotatedHeader=pageHeader.replacingOccurrences(of:"200 100",with:"260 170")
func rotatedPage(_ angle:Int,_ content:Int=10,_ annots:String="") -> String {
    rotatedHeader+"\(content) 0 R /Rotate \(angle) /CropBox [15 25 245 145] \(annots) >>"
}
let batchBytes=makePDF(["<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [13 0 R] >> >>",rootPages,
    rotatedPage(0),rotatedPage(90),rotatedPage(180),rotatedPage(270),
    rotatedPage(0,11),rotatedPage(0,10,"/Annots [12 0 R]"),rotatedPage(0,14),
    stream("0.5 g 0.7 0 0 0.7 23 0 cm 5 5 1 1 re f\n"),stream(marked),
    "<< /Type /Annot /Subtype /Widget /Parent 13 0 R /Rect [21 40 84 60] /P 8 0 R >>",
    "<< /FT /Sig /Kids [12 0 R] /T (Signature) >>", stream(initialsStream+foreign)])
try batchBytes.write(to:batchURL)
let off=try Document(batchURL).convert(batchURL,profile:learned,initials:savedDual.initials)
precondition(off.map(\.number)==[5,7] && off.map(\.initials)==[0,1] && off.map(\.addedInitials)==[false,false])
let plain=try Document(off[0].file)
precondition(plain.strokes.count==1 && !plain.strokes[0].matches(right))
let bothKnown=try Document(sharedURL).convert(sharedURL,profile:learned,initials:savedDual.initials,addInitials:true)
precondition(bothKnown.count==1 && bothKnown[0].signatures==1 && bothKnown[0].initials==1 && !bothKnown[0].addedInitials)
let repeatCard=try sheet(initialBox+initialBox,"Repeated")
let repeated=try Document(repeatCard).convert(repeatCard,profile:learned,initials:savedDual.initials)
precondition(repeated[0].initials==2 && repeated[0].signatures==0)
let untrained=try Document(batchURL).convert(batchURL,profile:learned)
precondition(untrained.map(\.number)==[5])
let blank=try sheet("0 g 1 1 1 1 re f\n","NoSignature")
do { _=try Document(blank).convert(blank,profile:learned);fatalError("Off switch added initials") }
catch { precondition(error is Problem) }
for ink in Ink.allCases {
    let batches=try [batchURL,blank].map {try Document($0).convert($0,profile:learned,initials:savedDual.initials,addInitials:true,ink:ink)}
    let pages=batches[0]
    precondition(pages.map(\.number)==[1,2,3,4,5,7] && batches[1].first?.initials==1)
    precondition(pages.map(\.signatures)==[0,0,0,0,1,0] && pages.map(\.initials)==[1,1,1,1,0,1])
    let copy=try Document(pages[0].file)
    precondition(pages.map(\.addedInitials)==[true,true,true,true,false,false])
    precondition(copy.strokes.count==1 && !copy.strokes[0].matches(right))
    let streamText=copy.pdf.streams.map{String(decoding:$0,as:UTF8.self)}
    precondition(streamText.contains{$0.contains(foreign)})
    let rgb=ink.rgb.map{String($0)}.joined(separator:" ")
    precondition(streamText.contains{$0.contains("q \(rgb) rg \(doc.strokes[0].path) f ")})
    precondition(streamText.contains{$0.contains("q \(rgb) rg \(shortMark) ")})
    precondition(streamText.filter{$0.contains("/KBInitials BMC")}.count==1)
    do { _=try Document(pages[0].file).convert(pages[0].file,profile:learned,initials:savedDual.initials,addInitials:true)
        fatalError("Double stamp on a processed page") } catch { precondition(error is Problem) }
    for i in [0,1,2,3,4,5,6] {
        let applied=copy.pdf.pageStreams[i].filter {streamText[$0.intValue].contains("/KBInitials BMC")}
        precondition(applied.count==(i<4 ? 1:0))
    }
    for page in pages.prefix(4) {
        guard let image=page.thumbnail(size:460),let bitmap=NSBitmapImageRep(data:image.tiffRepresentation!) else {fatalError("No thumbnail")}
        var colored = 0
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide {
                guard let c=bitmap.colorAt(x:x,y:y)?.usingColorSpace(.sRGB), c.blueComponent-c.redComponent>0.12 else { continue }
                precondition(x*2 > bitmap.pixelsWide && y*2 > bitmap.pixelsHigh, "AC-24 wrong corner on page \(page.number)")
                colored += 1
            }
        }
        precondition(colored>5,"AC-24 missing initials on page \(page.number)")
    }
    do { _=try Document(batches[1][0].file).convert(batches[1][0].file,profile:learned,initials:savedDual.initials,addInitials:true)
        fatalError("Repeated stamp") } catch { precondition(error is Problem) }
}
// AC-24. A single color selection may cover a sequence of filled paths.
let contiguous=try sheet("q /Cs1 cs 0 sc "+doc.strokes[0].path+"f "+shortMark+" f Q\n","Contiguous")
let knownTwo=try Document(contiguous).convert(contiguous,profile:learned,initials:savedDual.initials,addInitials:true)
precondition(knownTwo[0].signatures==1 && knownTwo[0].initials==1 && !knownTwo[0].addedInitials,"AC-24 consecutive fills")
let onlySecond=try Document(contiguous).convert(contiguous,profile:[],initials:savedDual.initials,addInitials:true)
precondition(onlySecond[0].signatures==0 && onlySecond[0].initials==1 && !onlySecond[0].addedInitials)
let mergedInitial=try sheet("q\n /KBInitials BMC\n0 0 1 rg 5 5 1 1 re f\nEMC\nQ\n","Merged")
do { _=try Document(mergedInitial).convert(mergedInitial,profile:learned,initials:savedDual.initials,addInitials:true)
    fatalError("Duplicate after merging streams") } catch {precondition(error is Problem)}
let reusedURL=dir.appendingPathComponent("Reused.pdf")
let reused=makePDF(["<< /Type /Catalog /Pages 2 0 R >>","<< /Type /Pages /Count 2 /Kids [3 0 R 4 0 R] >>",
    rotatedPage(0,5),rotatedPage(270,5),stream("q /Cs1 cs 0 sc \(sideways) f Q\n")])
try reused.write(to:reusedURL)
let reusedPages=try Document(reusedURL).convert(reusedURL,profile:learned)
precondition(reusedPages.map(\.number)==[1,2])
// A printed signature caption should block insertion. An incidental word in prose should not.
for (caption,exclude) in [("Unterschrift",true),("Signature:",true),("Unterschrift Auftraggeber",true),("Applicant Signature",true),("Ort, Datum, Unterschrift",true),("A signature is needed.",false)] {
    let data=makePDF(["<< /Type /Catalog /Pages 2 0 R >>","<< /Type /Pages /Count 1 /Kids [3 0 R] >>",
       "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 280 200] /Resources << /Font << /A 5 0 R >> >> /Contents 4 0 R >>",
       stream("BT /A 11 Tf 20 50 Td (\(caption)) Tj ET\n"),"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>"])
    let file=dir.appendingPathComponent("Caption.pdf")
    try data.write(to:file)
    do {
        let copies=try Document(file).convert(file,profile:learned,initials:savedDual.initials,addInitials:true)
        precondition(!exclude && copies[0].addedInitials)
    } catch {precondition(exclude && error.localizedDescription.contains("Keine Seite"))}
}
let finalBatch=try Data(contentsOf:batchURL)
precondition(finalBatch==batchBytes)
print("OK – AC-24 optional stamping, 4 rotations, crop, inherited field, original, existing initials, 3 inks, batch")
