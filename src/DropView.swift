import AppKit

final class DropView: NSView {
    var onDrop: (([URL]) -> Void)?
    var appearanceChanged: (() -> Void)?
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
        appearanceChanged?()
    }

    private var highlighted = false
    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes([.fileURL])
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError() }
    private func urls(_ pasteboard: NSPasteboard) -> [URL] {
        (pasteboard.readObjects(forClasses: [NSURL.self],
          options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? [])
          .filter { $0.pathExtension.lowercased() == "pdf" }
    }
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        highlighted = !urls(sender.draggingPasteboard).isEmpty
        needsDisplay = true
        return highlighted ? .copy : []
    }
    override func draggingExited(_ sender: NSDraggingInfo?) {
        highlighted = false; needsDisplay = true
    }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        highlighted = false; needsDisplay = true
        return acceptPDFs(from: sender.draggingPasteboard)
    }
    func acceptPDFs(from pasteboard: NSPasteboard) -> Bool {
        let files = urls(pasteboard)
        guard !files.isEmpty else { return false }
        onDrop?(files)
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
