import AppKit
import UniformTypeIdentifiers

final class DropView: NSView {
    var onDrop: (([URL]) -> Void)?
    private var highlighted = false
    override init(frame: NSRect) {
        super.init(frame: frame)
        registerForDraggedTypes([.fileURL])
        wantsLayer = true
    }
    required init?(coder: NSCoder) { fatalError() }
    private func urls(_ sender: NSDraggingInfo) -> [URL] {
        (sender.draggingPasteboard.readObjects(forClasses: [NSURL.self],
          options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? [])
          .filter { $0.pathExtension.lowercased() == "pdf" }
    }
    override func draggingEntered(_ sender: NSDraggingInfo) -> NSDragOperation {
        highlighted = !urls(sender).isEmpty
        needsDisplay = true
        return highlighted ? .copy : []
    }
    override func draggingExited(_ sender: NSDraggingInfo?) {
        highlighted = false; needsDisplay = true
    }
    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        highlighted = false; needsDisplay = true
        let files = urls(sender)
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

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let status = NSTextField(labelWithString: "Bereit")
    let log = NSTextView()
    let progress = NSProgressIndicator()
    let reveal = NSButton(title: "Im Finder zeigen", target: nil, action: nil)
    let queue = OperationQueue()
    var pending = 0
    var profile:Set<Data>?
    var ink = Ink(rawValue:UserDefaults.standard.integer(forKey:"ink")) ?? .royal
    let picker=NSButton()
    let intro=NSTextField(wrappingLabelWithString:"")
    let dropTitle=NSTextField(labelWithString:"")
    let dropHint=NSTextField(labelWithString:"")
    let chooseButton=NSButton()
    let resetButton=NSButton()
    let symbol=NSImageView(image:NSImage(systemSymbolName:"signature",accessibilityDescription:"Unterschrift")!)
    var learning=false
    var outputs: [URL] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        setup()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func setup() {
        guard window == nil else { return }
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInitiated
        NSApp.setActivationPolicy(.regular)
        let menu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: "Über Unterschrift Blau", action: #selector(about), keyEquivalent: "")
        appMenu.addItem(.separator())
        appMenu.addItem(withTitle: "Unterschrift Blau beenden", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        appMenuItem.submenu = appMenu
        menu.addItem(appMenuItem)
        let fileItem = NSMenuItem()
        let fileMenu = NSMenu(title: "Ablage")
        fileMenu.addItem(withTitle: "PDFs auswählen …", action: #selector(choose), keyEquivalent: "o")
        fileItem.submenu = fileMenu
        menu.addItem(fileItem)
        NSApp.mainMenu = menu

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 620, height: 610),
                          styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Unterschrift Blau"
        window.isReleasedWhenClosed = false
        window.center()
        let root = NSView()
        window.contentView = root
        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -28),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 25),
            stack.bottomAnchor.constraint(equalTo: root.bottomAnchor, constant: -24)
        ])

        let heading=NSTextField(labelWithString:"Deine Unterschrift. In")
        heading.font = .systemFont(ofSize:24,weight:.semibold)
        picker.isBordered=false
        picker.wantsLayer=true
        picker.layer?.cornerRadius=11
        picker.widthAnchor.constraint(equalToConstant:222).isActive=true
        picker.heightAnchor.constraint(equalToConstant:50).isActive=true
        picker.target=self; picker.action=#selector(pickInk)
        picker.setAccessibilityLabel("Tintenfarbe auswählen")
        let header=NSStackView(views:[heading,picker])
        header.spacing=10
        stack.addArrangedSubview(header)
        intro.textColor = .secondaryLabelColor
        stack.addArrangedSubview(intro)
        intro.widthAnchor.constraint(equalTo:stack.widthAnchor).isActive=true
        cardButton.title="Signaturkarte in Vorschau öffnen"
        cardButton.target=self;cardButton.action=#selector(openCard)
        cardButton.bezelStyle = .rounded;cardButton.controlSize = .large
        cardButton.bezelColor = .systemBlue
        cancelCard.title="Abbrechen";cancelCard.target=self;cancelCard.action=#selector(stopCard)
        cardRow.addArrangedSubview(cardButton);cardRow.addArrangedSubview(cancelCard)
        stack.addArrangedSubview(cardRow)
        let drop = DropView()
        drop.translatesAutoresizingMaskIntoConstraints = false
        drop.onDrop = { [weak self] in self?.enqueue($0) }
        stack.addArrangedSubview(drop)
        drop.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        drop.heightAnchor.constraint(equalToConstant: 135).isActive = true
        symbol.symbolConfiguration=NSImage.SymbolConfiguration(pointSize:36,weight:.regular)
        dropTitle.font = .systemFont(ofSize:17,weight:.medium)
        dropHint.font = .systemFont(ofSize:12)
        dropHint.textColor = .secondaryLabelColor
        let dropStack=NSStackView(views:[symbol,dropTitle,dropHint])
        dropStack.orientation = .vertical
        dropStack.spacing = 10
        dropStack.translatesAutoresizingMaskIntoConstraints = false
        drop.addSubview(dropStack)
        NSLayoutConstraint.activate([
            dropStack.centerXAnchor.constraint(equalTo: drop.centerXAnchor),
            dropStack.centerYAnchor.constraint(equalTo: drop.centerYAnchor)
        ])

        chooseButton.target=self; chooseButton.action=#selector(choose)
        chooseButton.bezelStyle = .rounded
        reveal.target = self; reveal.action = #selector(showOutputs)
        reveal.bezelStyle = .rounded; reveal.isEnabled = false
        resetButton.title="Unterschrift vergessen …"
        resetButton.target=self; resetButton.action=#selector(reset)
        let buttons = NSStackView(views: [chooseButton, reveal, resetButton])
        buttons.spacing = 8
        stack.addArrangedSubview(buttons)

        progress.style = .spinning
        progress.controlSize = .small
        progress.isDisplayedWhenStopped = false
        status.font = .systemFont(ofSize: 13, weight: .medium)
        let statusRow = NSStackView(views: [progress, status])
        statusRow.spacing = 8
        stack.addArrangedSubview(statusRow)

        let scroll = NSScrollView()
        scroll.hasVerticalScroller = true
        scroll.borderType = .noBorder
        scroll.drawsBackground = false
        log.isEditable = false
        log.isSelectable = true
        log.drawsBackground = false
        log.font = .systemFont(ofSize: 12)
        log.textColor = .labelColor
        log.isHorizontallyResizable = false
        log.isVerticallyResizable = true
        log.autoresizingMask = [.width]
        log.textContainer?.widthTracksTextView = true
        log.textContainerInset = NSSize(width: 0, height: 3)
        scroll.documentView = log
        stack.addArrangedSubview(scroll)
        scroll.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 65).isActive = true

        let foot = NSTextField(wrappingLabelWithString: "Nur für schwarze Vektor-Unterschriften aus Vorschau. Die Verarbeitung bleibt auf diesem Mac. Scans und digital signierte PDFs werden übersprungen.")
        foot.font = .systemFont(ofSize: 11)
        foot.textColor = .secondaryLabelColor
        stack.addArrangedSubview(foot)
        foot.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        do {profile=try Profile.read()} catch {append(error.localizedDescription)}
        refresh()
    }
    var cardURL:URL?
    var watch:Timer?
    var lastCard:Data?
    var lastRead:Data?
    let cardButton=NSButton()
    let cancelCard=NSButton()
    let cardRow=NSStackView()
    func endCard() {
        watch?.invalidate();watch=nil
        if let file=cardURL {Card.discard(file)}
        cardURL=nil;lastCard=nil;lastRead=nil
    }
    func applicationWillTerminate(_ notification:Notification) {endCard()}
    @objc func stopCard() {
        guard !learning else {return}
        endCard();refresh();log.string=""
    }
    @objc func openCard() {
        guard !learning,profile==nil else {return}
        do {
            guard let preview=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Preview") else {throw Problem("Vorschau ist nicht verfügbar. Wähle ein bereits unterschriebenes PDF.")}
            if cardURL==nil {
                let file=try Card.create()
                cardURL=file;lastCard=try Data(contentsOf:file)
            }
            guard let file=cardURL else {return}
            refresh()
            let configuration=NSWorkspace.OpenConfiguration()
            configuration.addsToRecentItems=false
            NSWorkspace.shared.open([file],withApplicationAt:preview,configuration:configuration){[weak self] _,error in
                DispatchQueue.main.async {
                    guard let self,self.cardURL==file else {return}
                    if let error {self.stopCard();self.log.string=error.localizedDescription;return}
                    self.watch?.invalidate()
                    self.watch=Timer.scheduledTimer(withTimeInterval:0.65,repeats:true){[weak self] _ in self?.checkCard()}
                }
            }
        } catch {endCard();refresh();log.string=error.localizedDescription}
    }
    func checkCard() {
        guard !learning,profile==nil,let url=cardURL,let data=try? Data(contentsOf:url),!data.isEmpty,data != lastCard else {return}
        if data != lastRead {lastRead=data;return}
        lastCard=data;lastRead=nil
        enqueue([url])
    }
    func refresh() {
        let first=profile==nil
        cardRow.isHidden = !first
        cancelCard.isHidden=cardURL==nil
        cardButton.title=cardURL==nil ? "Signaturkarte in Vorschau öffnen" : "Zurück zur Signaturkarte"
        chooseButton.title=first ? "Unterschriebenes PDF auswählen …" : "PDFs auswählen …"
        resetButton.isHidden=first; reveal.isHidden=first
        intro.stringValue=first ? "Wähle in Vorschau deine Unterschrift aus und sichere die Karte mit ⌘S. Die App erkennt sie automatisch. Noch keine Unterschrift? Erstelle sie dort mit Kamera, Trackpad oder iPhone." : "Ziehe ein oder mehrere PDFs auf die App. Die blauen Kopien werden mit dem Zusatz _sig-ms neben den Originalen gespeichert."
        dropTitle.stringValue=first ? "Schon ein PDF unterschrieben?" : "PDFs hierher ziehen"
        dropHint.stringValue=first ? "Ziehe es zum Anlernen direkt hierher." : "Oder direkt auf das App-Symbol im Finder"
        status.stringValue=first ? (cardURL==nil ? "Schritt 1 von 2 · Unterschrift auswählen" : "Warte auf die gespeicherte Signaturkarte …") : "Bereit"
        updateColor()
    }
    func updateColor() {
        let dark=window.effectiveAppearance.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua
        let color=dark ? ink.color.blended(withFraction:0.48,of:.white)! : ink.color
        picker.layer?.backgroundColor=color.withAlphaComponent(0.12).cgColor
        picker.attributedTitle=NSAttributedString(string:ink.title+"  ⌄",attributes:[.font:NSFont.systemFont(ofSize:23,weight:.semibold),.foregroundColor:color])
        symbol.contentTintColor=color
    }
    @objc func pickInk() {
        let menu=NSMenu()
        menu.minimumWidth=222
        menu.font = .systemFont(ofSize:18,weight:.medium)
        for shade in Ink.allCases {
            let item=NSMenuItem(title:shade.title,action:#selector(setInk(_:)),keyEquivalent:"")
            item.target=self; item.tag=shade.rawValue; item.state=shade==ink ? .on : .off
            let label=NSMutableAttributedString(string:"●  ",attributes:[.foregroundColor:shade.color,.font:NSFont.systemFont(ofSize:23)])
            label.append(NSAttributedString(string:shade.title,attributes:[.font:NSFont.systemFont(ofSize:18,weight:.medium)]))
            item.attributedTitle=label
            menu.addItem(item)
        }
        menu.popUp(positioning:nil,at:NSPoint(x:0,y:picker.isFlipped ? picker.bounds.height+4 : -4),in:picker)
    }
    @objc func setInk(_ sender:NSMenuItem) {
        ink=Ink(rawValue:sender.tag) ?? .royal
        UserDefaults.standard.set(ink.rawValue,forKey:"ink");updateColor()
    }
    @objc func reset() {
        guard pending==0 else {return}
        let alert=NSAlert()
        alert.messageText="Gelernte Unterschrift vergessen?"
        alert.informativeText="Die lokalen Prüfsummen werden aus dem Schlüsselbund gelöscht. Anschließend kannst du eine andere Unterschrift einrichten."
        alert.addButton(withTitle:"Abbrechen");alert.addButton(withTitle:"Vergessen")
        if alert.runModal() == .alertSecondButtonReturn {
            do {try Profile.clear();profile=nil;log.string="";outputs=[];reveal.isEnabled=false;refresh()} catch {append(error.localizedDescription)}
        }
    }

    @objc func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.pdf]
        panel.allowsMultipleSelection = profile != nil
        panel.canChooseDirectories = false
        panel.beginSheetModal(for: window) { [weak self] response in
            if response == .OK { self?.enqueue(panel.urls) }
        }
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        setup()
        enqueue(filenames.map { URL(fileURLWithPath: $0) })
        sender.reply(toOpenOrPrint: .success)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window.makeKeyAndOrderFront(nil)
        return true
    }

    func enqueue(_ urls: [URL]) {
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        guard !learning,let first=urls.first else {return}
        guard let profile else {
            let isCard=first==cardURL;learning=true;status.stringValue="Unterschrift wird geprüft …";progress.startAnimation(nil)
            chooseButton.isEnabled=false
            queue.addOperation { [weak self] in
                let result=Result { try Document(first).strokes }
                DispatchQueue.main.async {
                    guard let self else {return}
                    self.learning=false;self.chooseButton.isEnabled=true;self.progress.stopAnimation(nil)
                    self.refresh()
                    do {
                        let candidates=try result.get()
                        var i=0
                        while true {
                            let candidate=candidates[i]
                            let panel=NSAlert()
                            panel.messageText="2. Ist das deine Unterschrift?"
                            panel.informativeText="Form \(i+1) von \(candidates.count) · Nur Prüfsummen der Form werden lokal im Schlüsselbund gespeichert. Du kannst sie jederzeit löschen."
                            let image=NSImage(size:NSSize(width:320,height:105),flipped:false){r in
                                NSColor.white.setFill();r.fill()
                                let b=candidate.shape.boundingBox
                                let scale=min(290/b.width,82/b.height)
                                let c=NSGraphicsContext.current!.cgContext
                                c.translateBy(x:r.midX,y:r.midY);c.scaleBy(x:scale,y:scale);c.translateBy(x:-b.midX,y:-b.midY)
                                c.addPath(candidate.shape);c.setFillColor(self.ink.color.cgColor);c.fillPath()
                                return true
                            }
                            let view=NSImageView(image:image);view.frame=NSRect(origin:.zero,size:image.size);panel.accessoryView=view
                            if !isCard {panel.addButton(withTitle:"Speichern und einfärben")}
                            panel.addButton(withTitle:isCard ? "Unterschrift übernehmen" : "Nur anlernen")
                            panel.addButton(withTitle:"Abbrechen")
                            if candidates.count>1 {panel.addButton(withTitle:"Nächste Form")}
                            let response=panel.runModal()
                            if response.rawValue==(isCard ? 1002 : 1003) {i=(i+1)%candidates.count;continue}
                            guard response == .alertFirstButtonReturn || (!isCard && response == .alertSecondButtonReturn) else {if isCard {self.stopCard()};return}
                            try Profile.save(candidate.hashes)
                            self.endCard();self.profile=candidate.hashes;self.refresh()
                            self.log.string="Unterschrift eingerichtet."
                            let batch = !isCard && response == .alertFirstButtonReturn ? urls : Array(urls.dropFirst())
                            if !batch.isEmpty {self.enqueue(batch)}
                            return
                        }
                    } catch {self.log.string=error.localizedDescription}
                }
            }
            return
        }
        if pending==0 {outputs=[];log.string="";reveal.isEnabled=false}
        let color=ink
        var seen=Set<URL>()
        for url in urls where seen.insert(url).inserted {
            pending+=1;resetButton.isEnabled=false;progress.startAnimation(nil)
            status.stringValue="Verarbeitung läuft …"
            queue.addOperation { [weak self] in
                let result=Result {try autoreleasepool {try Document(url).convert(url,profile:profile,ink:color)}}
                DispatchQueue.main.async {
                    guard let self else {return}
                    self.pending-=1
                    switch result {
                    case .success(let (file,count)):
                        self.outputs.append(file); self.reveal.isEnabled=true
                        self.append("✓ \(file.lastPathComponent) · \(color.title) · \(count == 1 ? "1 Unterschrift" : "\(count) Unterschriften")")
                    case .failure(let error):self.append("\(url.lastPathComponent) – \(error.localizedDescription)")
                    }
                    if self.pending==0 {
                        self.progress.stopAnimation(nil);self.resetButton.isEnabled=true
                        self.status.stringValue=self.outputs.isEmpty ? "Keine Kopie erstellt" : "\(self.outputs.count) PDF-Kopie(n) gespeichert"
                    }
                }
            }
        }
    }
    func append(_ text: String) {
        log.string += (log.string.isEmpty ? "" : "\n\n") + text
        log.scrollToEndOfDocument(nil)
    }
    @objc func showOutputs() {
        NSWorkspace.shared.activateFileViewerSelecting(outputs)
    }
    @objc func about() {
        let alert = NSAlert()
        alert.messageText = "Unterschrift Blau"
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "–"
        let build = info["CFBundleVersion"] as? String ?? "–"
        alert.informativeText = """
        Version \(version) (Build \(build))
        Autor und Herausgeber
        Matthias Schrader · © 2026

        Die App verarbeitet PDFs lokal und speichert Prüfsummen deiner Unterschrift im Schlüsselbund dieses Mac.

        Apache License 2.0
        Die Lizenztexte enthalten die Bedingungen zu Gewährleistung und Haftung.

        Enthält qpdf 12.4.4 (Apache 2.0) und libjpeg-turbo 3.2.2 (IJG, BSD und zlib).
        This software is based in part on the work of the Independent JPEG Group.
        """
        alert.addButton(withTitle:"Schließen")
        alert.addButton(withTitle:"Lizenzen anzeigen")
        if alert.runModal() == .alertSecondButtonReturn {NSWorkspace.shared.open(Bundle.main.resourceURL!.appendingPathComponent("Lizenzen"))}
    }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard pending > 0 || learning else { return .terminateNow }
        let alert = NSAlert()
        alert.messageText = "PDF-Verarbeitung läuft noch"
        alert.informativeText = "Bitte die Verarbeitung abschließen lassen."
        alert.addButton(withTitle: "Weiterarbeiten")
        alert.runModal()
        return .terminateCancel
    }
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
