import AppKit

final class DropView: NSView {
    var onDrop: (([URL]) -> Void)?
    var appearanceChanged: (() -> Void)?
    override func viewDidChangeEffectiveAppearance() {
        super.viewDidChangeEffectiveAppearance()
        needsDisplay = true
        appearanceChanged?()
    }

    // Both panels share this one drag destination, including the gap between them.
    let signatureBlock = NSView()
    let initialsBlock = NSView()
    private var initialsActive = false
    private lazy var split = signatureBlock.trailingAnchor.constraint(equalTo: initialsBlock.leadingAnchor, constant: -10)

    func setInitials(visible: Bool, active: Bool) {
        initialsBlock.isHidden = !visible
        split.isActive = visible
        initialsActive = active
        needsDisplay = true
    }

    private var highlighted = false {
        didSet { if highlighted != oldValue { needsDisplay = true } }
    }
    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes([.fileURL])
        wantsLayer = true
        for block in [signatureBlock, initialsBlock] {
            block.translatesAutoresizingMaskIntoConstraints = false
            addSubview(block)
            block.topAnchor.constraint(equalTo: topAnchor, constant: 2).isActive = true
            block.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -2).isActive = true
        }
        signatureBlock.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2).isActive = true
        initialsBlock.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2).isActive = true
        initialsBlock.widthAnchor.constraint(equalToConstant: 170).isActive = true
        let fullWidth = signatureBlock.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -2)
        fullWidth.priority = .defaultHigh
        fullWidth.isActive = true
        initialsBlock.isHidden = true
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
        drawBlock(signatureBlock.frame, active: true)
        if !initialsBlock.isHidden {
            drawBlock(initialsBlock.frame, active: initialsActive)
        }
    }

    private func drawBlock(_ rect: NSRect, active: Bool) {
        let path = NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)
        let gray = NSColor(srgbRed: 242/255, green: 243/255, blue: 245/255, alpha: 1)
        let inactive = effectiveAppearance.usesDarkColors ? NSColor(white: 0.18, alpha: 1) : gray
        let blue = NSColor.systemBlue
        let showHighlight = active && highlighted
        (active ? blue.withAlphaComponent(showHighlight ? 0.13 : 0.035) : inactive).setFill()
        path.fill()
        let border = active ? blue.withAlphaComponent(0.3) : NSColor.separatorColor
        (showHighlight ? blue.withAlphaComponent(0.9) : border).setStroke()
        path.lineWidth = showHighlight ? 2 : 1
        path.stroke()
    }
}

// Keep the original ink recognizable on a small sheet of paper in dark mode.
final class SignaturePreview: NSImageView {
    // The two stored masks have different transparent margins. Align only the
    // display copies, keeping the full resolution stamping mask untouched.
    func setPreview(_ source: NSImage?, alignInk: Bool) {
        guard alignInk, let source,
              let cg = source.cgImage(forProposedRect: nil, context: nil, hints: nil),
              let bitmap = CGContext(data: nil, width: cg.width, height: cg.height,
                  bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue),
              let pixels = bitmap.data?.assumingMemoryBound(to: UInt8.self) else {
            image = source
            return
        }
        bitmap.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
        func hasInk(_ y: Int) -> Bool {
            let row = pixels.advanced(by: y * bitmap.bytesPerRow)
            return (0..<cg.width).contains { row[4 * $0 + 3] > 16 }
        }
        let rows = 0..<cg.height
        guard let top = rows.first(where: hasInk), let bottom = rows.last(where: hasInk) else {
            image = source
            return
        }

        // Bitmap rows run downward, AppKit drawing coordinates upward.
        let margin: CGFloat = 4.0 / 66.0
        let below = CGFloat(cg.height - 1 - bottom) / CGFloat(cg.height)
        let inkHeight = CGFloat(bottom - top + 1) / CGFloat(cg.height)
        let scale = min(1, (1 - 2 * margin) / inkHeight)
        image = NSImage(size: source.size, flipped: false) { rect in
            let width = rect.width * scale, height = rect.height * scale
            source.draw(in: NSRect(x: rect.midX - width / 2,
                y: rect.minY + rect.height * margin - below * height, width: width, height: height))
            return true
        }
    }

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
