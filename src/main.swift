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
    var profile:StoredProfile?
    let root = NSView()
    let headerTitle=NSTextField(labelWithString:"")
    let instructions=NSStackView()
    let drop = DropView()
    let previewImage = NSImageView()
    let guideButton = NSButton()
    var guide:Guide?
    @objc func showGuide() {
        guard !learning else {return}
        closeGuide()
        let film=Guide(canCreate:profile?.image == nil,waiting:cardURL != nil)
        film.open={ [weak self] in self?.closeGuide(); self?.openCard() }
        film.close={ [weak self] in self?.closeGuide() }
        guide=film
        window.contentView=film
        window.makeKeyAndOrderFront(nil)
    }
    func closeGuide() {
        guard guide != nil else {return}
        window.contentView=root
        guide=nil
    }
    var ink = Ink(rawValue:UserDefaults.standard.integer(forKey:"ink")) ?? .royal
    let picker=NSButton()
    let intro=NSTextField(wrappingLabelWithString:"")
    let dropTitle=NSTextField(labelWithString:"")
    let dropHint=NSTextField(labelWithString:"")
    let chooseButton=NSButton()
    let resetButton=NSButton()
    var learning=false
    var outputs: [URL] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        setup()
        if profile == nil && cardURL == nil {showGuide()}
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
        appMenu.addItem(withTitle:"Anleitungsfilm ansehen",action:#selector(showGuide),keyEquivalent:"?")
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

        let heading=headerTitle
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
        guideButton.title="Anleitungsfilm ansehen"
        guideButton.target=self;guideButton.action=#selector(showGuide)
        guideButton.bezelStyle = .rounded
        cardRow.addArrangedSubview(guideButton)
        stack.addArrangedSubview(cardRow)
        instructions.orientation = .vertical
        instructions.alignment = .leading
        instructions.spacing=18
        for (n,entry) in [
            ("Karte in Vorschau öffnen","Klicke in Vorschau auf „Unterschreiben“. Fehlt die Taste, klicke zuerst auf „Markierungen“."),
            ("Unterschrift auswählen","Wähle deine schwarze Unterschrift. Noch keine gespeichert? Unterschreibe auf weißem Papier und halte es im Bereich „Kamera“ an die blaue Linie. Klicke auf „Fertig“ und wähle die neue Unterschrift."),
            ("Einsetzen und bestätigen","Ziehe die schwarze Unterschrift in das Feld. Sichere mit ⌘S und bestätige die erkannte Form in Unterschrift Blau.")
        ].enumerated() {
            let number=NSTextField(labelWithString:"\(n+1)")
            number.font = .systemFont(ofSize:22,weight:.semibold)
            number.textColor = .systemBlue
            number.widthAnchor.constraint(equalToConstant:28).isActive=true
            let title=NSTextField(labelWithString:entry.0)
            title.font = .systemFont(ofSize:15,weight:.semibold)
            let detail=NSTextField(wrappingLabelWithString:entry.1)
            detail.widthAnchor.constraint(equalToConstant:504).isActive=true
            detail.textColor = .secondaryLabelColor
            let notes=NSStackView(views:[title,detail])
            notes.orientation = .vertical;notes.alignment = .leading;notes.spacing=3
            let row=NSStackView(views:[number,notes]);row.alignment = .top
            instructions.addArrangedSubview(row)
        }
        stack.addArrangedSubview(instructions)
        drop.translatesAutoresizingMaskIntoConstraints = false
        drop.onDrop = { [weak self] in self?.enqueue($0) }
        stack.addArrangedSubview(drop)
        drop.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        drop.heightAnchor.constraint(equalToConstant: 135).isActive = true
        dropTitle.font = .systemFont(ofSize:17,weight:.medium)
        dropHint.font = .systemFont(ofSize:12)
        dropHint.textColor = .secondaryLabelColor
        previewImage.imageScaling = .scaleProportionallyUpOrDown
        previewImage.setAccessibilityLabel("Deine Unterschrift in Königsblau")
        previewImage.widthAnchor.constraint(equalToConstant:240).isActive=true
        previewImage.heightAnchor.constraint(equalToConstant:66).isActive=true
        let dropStack=NSStackView(views:[previewImage,dropTitle,dropHint])
        dropStack.orientation = .vertical
        dropStack.spacing = 6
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
        resetButton.title="Unterschrift löschen …"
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

        let foot = NSTextField(wrappingLabelWithString: "Nur die auf der Karte gelernte schwarze Unterschrift aus Apple Vorschau wird eingefärbt. Nutze dafür „Unterschreiben“. Andere Apps, Scans, Fotos und digital signierte PDFs werden nicht unterstützt.")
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
        guard !learning,profile?.image==nil else {return}
        do {
            guard let preview=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Preview") else {throw Problem("Apple Vorschau ist zum Einrichten erforderlich.")}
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
        guard !learning,profile?.image==nil,let url=cardURL,let data=try? Data(contentsOf:url),!data.isEmpty,data != lastCard else {return}
        if data != lastRead {lastRead=data;return}
        lastCard=data;lastRead=nil
        enqueue([url])
    }
    func refresh() {
        let first=profile==nil
        let waiting=cardURL != nil
        let thumbnail=profile?.image
        previewImage.image=thumbnail;previewImage.isHidden=thumbnail==nil
        cardButton.isHidden=thumbnail != nil
        cancelCard.isHidden = !waiting
        cardButton.title=waiting ? "Zurück zur Signaturkarte" : (first ? "Signaturkarte in Vorschau öffnen" : "Vorschaubild ergänzen")
        chooseButton.title="PDFs auswählen …"
        chooseButton.isHidden=first
        resetButton.isHidden=first; reveal.isHidden=first
        drop.isHidden=first
        instructions.isHidden = !first
        headerTitle.stringValue = first ? "Deine Signaturkarte" : "Deine Unterschrift. In"
        picker.isHidden = first
        intro.stringValue=first ? (waiting ? "Setze in Apple Vorschau deine schwarze Unterschrift in den Rahmen der Karte. Sichere mit ⌘S und bestätige hier die erkannte Form." : "Erstelle zuerst eine PDF-Signaturkarte. Damit lernt die App, welche Unterschrift aus Apple Vorschau sie später einfärben soll.") : "Unterschreibe dein PDF in Apple Vorschau mit derselben gespeicherten Unterschrift. Sichere mit ⌘S und ziehe das PDF hierher. Die farbige Kopie endet auf _sig_blue.pdf."
        dropTitle.stringValue="PDFs mit deiner Vorschau-Unterschrift hierher ziehen"
        dropHint.stringValue=thumbnail == nil ? "Version 2.2 speicherte nur Prüfsummen. Ergänze das Bild mit der Karte." : "Deine Unterschrift in Königsblau · Ausgabefarbe oben wählen"
        status.stringValue=waiting ? "Warte auf die gespeicherte Signaturkarte …" : (first ? "Noch keine Signaturkarte eingerichtet" : "Bereit")
        updateColor()
    }
    func updateColor() {
        let dark=window.effectiveAppearance.bestMatch(from:[.darkAqua,.aqua]) == .darkAqua
        let color=dark ? ink.color.blended(withFraction:0.48,of:.white)! : ink.color
        picker.layer?.backgroundColor=color.withAlphaComponent(0.12).cgColor
        picker.attributedTitle=NSAttributedString(string:ink.title+"  ⌄",attributes:[.font:NSFont.systemFont(ofSize:23,weight:.semibold),.foregroundColor:color])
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
        guard pending==0, !learning, profile != nil else {return}
        let alert=NSAlert()
        alert.alertStyle = .warning
        alert.messageText="Wirklich löschen?"
        alert.informativeText="Deine importierte Unterschrift wird aus Unterschrift Blau entfernt. Das Vorschaubild und die Prüfsummen werden aus dem lokalen Schlüsselbund gelöscht. Deine Unterschrift in Apple Vorschau und deine PDFs bleiben erhalten."
        let cancel=alert.addButton(withTitle:"Abbrechen")
        cancel.keyEquivalent="\u{1b}"
        alert.window.defaultButtonCell=cancel.cell as? NSButtonCell
        let delete=alert.addButton(withTitle:"Unterschrift löschen")
        delete.hasDestructiveAction=true
        delete.keyEquivalent=""
        do {
            guard try Profile.deleteIfConfirmed(alert.runModal(),remove:Profile.clear) else {return}
            endCard()
            profile=nil
            previewImage.image=nil
            log.string=""
            outputs=[]
            reveal.isEnabled=false
            refresh()
            showGuide()
        } catch {
            status.stringValue="Löschen fehlgeschlagen"
            append(error.localizedDescription)
        }
    }

    @objc func choose() {
        closeGuide()
        guard profile != nil else {openCard();return}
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
        guard !learning,let first=urls.first else {return}
        if first == cardURL {
            learning=true
            queue.addOperation { [weak self] in
                let result=Result {try Document(first).strokes}
                DispatchQueue.main.async {
                    guard let self else {return}
                    defer {self.learning=false}
                    guard self.cardURL == first else {return}
                    self.closeGuide()
                    self.refresh()
                    do {
                        let candidates=try result.get()
                        let matches=candidates.filter { candidate in
                            guard let old=self.profile else {return true}
                            return candidate.hashes.intersection(old.hashes).count>=3
                        }
                        guard matches.count==1,let candidate=matches.first else {
                            throw Problem(matches.isEmpty ? "Diese Form passt nicht zum Profil. Verwende dieselbe gespeicherte Unterschrift aus Vorschau." : "Bitte füge genau eine Unterschrift in die Karte ein und sichere erneut mit ⌘S.")
                        }
                        let proposed=try StoredProfile(candidate)
                        guard let image=proposed.image else {throw Problem("Vorschaubild fehlt.")}
                        NSApp.activate(ignoringOtherApps:true)
                        self.window.makeKeyAndOrderFront(nil)
                        let panel=NSAlert()
                        panel.messageText="Ist das deine Unterschrift?"
                        panel.informativeText="Die App speichert Prüfsummen und dieses kleine Vorschaubild im lokalen Schlüsselbund. Das Bild ist im App-Fenster sichtbar. Mit „Unterschrift löschen“ löschst du beides."
                        let view=NSImageView(image:image)
                        view.frame=NSRect(x:0,y:0,width:320,height:88)
                        panel.accessoryView=view
                        panel.addButton(withTitle:"Unterschrift übernehmen")
                        panel.addButton(withTitle:"Karte korrigieren")
                        guard panel.runModal() == .alertFirstButtonReturn else {
                            self.log.string="Ändere die Karte in Vorschau und sichere erneut mit ⌘S."
                            return
                        }
                        guard self.cardURL==first, let current=try? Data(contentsOf:first),current==self.lastCard else {
                            throw Problem("Die Karte wurde geändert. Bitte prüfe die neue Form.")
                        }
                        try Profile.save(proposed)
                        self.endCard();self.profile=proposed;self.refresh()
                        self.log.string="Eingerichtet. Setze jetzt dieselbe Unterschrift in Vorschau in dein erstes PDF ein."
                    } catch {
                        NSApp.activate(ignoringOtherApps:true)
                        self.window.makeKeyAndOrderFront(nil)
                        self.status.stringValue="Signaturkarte prüfen"
                        self.log.string=error.localizedDescription
                    }
                }
            }
            return
        }
        NSApp.activate(ignoringOtherApps:true)
        guard let profile else {
            if cardURL == nil && guide == nil {showGuide()}
            status.stringValue="Bitte erst die Signaturkarte einrichten und danach die PDFs erneut ablegen."
            return
        }
        closeGuide()
        if pending==0 {outputs=[];log.string="";reveal.isEnabled=false}
        let color=ink
        var seen=Set<URL>()
        for url in urls where seen.insert(url).inserted {
            pending+=1;resetButton.isEnabled=false;progress.startAnimation(nil)
            status.stringValue="Verarbeitung läuft …"
            queue.addOperation { [weak self] in
                let result=Result {try autoreleasepool {try Document(url).convert(url,profile:profile.hashes,ink:color)}}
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

        Die App verarbeitet PDFs lokal und speichert Prüfsummen und ein kleines Bild deiner Unterschrift im Schlüsselbund dieses Mac.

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
