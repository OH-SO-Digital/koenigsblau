import AppKit

final class DropView: NSView {
    var onDrop: (([URL]) -> Void)?
    var appearanceChanged: (() -> Void)?
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
        appearanceChanged?()
    }

    private var highlighted = false {
        didSet { if highlighted != oldValue { needsDisplay = true } }
    }
    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes([.fileURL])
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError() }
    private static func isPDF(_ url: URL) -> Bool {
        url.isFileURL && url.pathExtension.lowercased() == "pdf"
    }
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        // Finder can provide URLs lazily. Stop at the first PDF until the user drops.
        highlighted = sender.draggingPasteboard.pasteboardItems?.contains { item in
            guard let value = item.string(forType: .fileURL), let url = URL(string: value) else { return false }
            return Self.isPDF(url)
        } == true
        return highlighted ? .copy : []
    }
    override func draggingUpdated(_ sender: NSDraggingInfo) -> NSDragOperation {
        highlighted ? .copy : []
    }
    override func wantsPeriodicDraggingUpdates() -> Bool { false }
    override func draggingExited(_ sender: NSDraggingInfo?) {
        highlighted = false
    }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        highlighted = false
        // Capture the granted file URLs while the drag pasteboard is valid.
        // Let Finder finish the drop before activating and resizing the window.
        guard let onDrop, let urls = sender.draggingPasteboard.readObjects(
            forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]
        ) as? [URL] else { return false }
        let files = urls.filter(Self.isPDF)
        guard !files.isEmpty else { return false }
        DispatchQueue.main.async { onDrop(files) }
        return true
    }
    override func draw(_ dirtyRect: NSRect) {
        super.draw(dirtyRect)
        let rect = bounds.insetBy(dx: 2, dy: 2)
        NSColor.controlAccentColor.withAlphaComponent(highlighted ? 0.13 : 0.035).setFill()
        let path = NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)
        path.fill()
        NSColor.controlAccentColor.withAlphaComponent(highlighted ? 0.9 : 0.3).setStroke()
        path.lineWidth = highlighted ? 2 : 1
        path.stroke()
    }
}

// Keep the original ink recognizable on a small sheet of paper in dark mode.
final class SignaturePreview: NSImageView {
    override func viewDidMoveToSuperview() {
        super.viewDidMoveToSuperview()
        // NSImageView registers its own PDF and image destinations by default.
        unregisterDraggedTypes()
    }

    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        if image != nil && effectiveAppearance.usesDarkColors {
            NSColor(white: 0.95, alpha: 1).setFill()
            NSBezierPath(roundedRect: bounds, xRadius: 9, yRadius: 9).fill()
        }
        super.draw(dirtyRect)
    }
}
