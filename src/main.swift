import SwiftUI
import UniformTypeIdentifiers
import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    let stack = NSStackView()
    let status = NSTextField(labelWithString: "")
    let statusRow = NSStackView()
    let scroll = NSScrollView()
    let log = NSTextView()
    let progress = NSProgressIndicator()
    let queue = OperationQueue()
    var pending = 0
    var profile:StoredProfile?
    let root = NSView()
    @MainActor private lazy var updates = Updates()
    let headerTitle=NSTextField(labelWithString:"")
    let drop = DropView()
    let previewImage = SignaturePreview()
    let initialsImage = SignaturePreview()
    let previewRow = NSStackView()
    let separator = NSBox()
    let stampSwitch = NSSwitch()
    let stampRow = NSStackView()
    let guideButton = NSButton()
    let setupState=SetupState()
    lazy var onboarding = NSHostingView(rootView: SetupView(state:setupState,
        open:{[weak self] in self?.openCard()}, choose:{[weak self] in self?.importCard()},
        cancel:{[weak self] in self?.stopCard()}))
    var movieSheet:NSWindow?
    @objc func showIntro() {
        guard !learning, cardURL == nil, window.attachedSheet == nil else { return }
        window.makeKeyAndOrderFront(nil)
        if profile == nil { setupState.showIntro = true; return }
        showMovieSheet(IntroFilm { [weak self] in self?.closeGuide() })
    }
    @objc func showGuide() {
        guard !learning else {return}
        if profile == nil {
            setupState.showIntro = false
            setupState.playing = true
            return
        }
        guard window.attachedSheet==nil else {return}
        showMovieSheet(MovieView { [weak self] in self?.closeGuide() })
    }
    private func showMovieSheet<Content: View>(_ view: Content) {
        let sheet=NSWindow(contentViewController:NSHostingController(rootView:view))
        movieSheet=sheet
        window.beginSheet(sheet)
    }
    func closeGuide() {
        setupState.playing=false
        if let sheet=movieSheet {window.endSheet(sheet);movieSheet=nil}
    }
    func notifySetup(_ text:String) {
        if profile==nil || setupState.editing {setupState.message=text} else {
            log.string=text
            fitMainWindow()
        }
    }
    var ink = Ink.saved(in:UserDefaults.standard)
    let picker=NSButton()
    let intro=NSTextField(wrappingLabelWithString:"")
    let dropTitle=NSTextField(labelWithString:"")
    let dropHint=NSTextField(labelWithString:"")
    let foot=NSTextField(wrappingLabelWithString:"")
    let resetButton=NSButton()
    var learning=false
    var savedCount = 0
    var totalCount = 0
    let results = ResultPages()
    lazy var thumbnails = NSHostingView(rootView: ResultPagesView(results: results))

    func applicationDidFinishLaunching(_ notification: Notification) {
        setup()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        if let menu = NSApp.mainMenu?.items.first?.submenu {
            updates.start(in: window, menu: menu)
            menu.addItem(.separator())
            menu.addItem(withTitle: L("Königsblau beenden"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        }
    }

    func setup() {
        guard window == nil else { return }
        queue.maxConcurrentOperationCount = 1
        queue.qualityOfService = .userInitiated
        NSApp.setActivationPolicy(.regular)
        let menu = NSMenu()
        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(withTitle: L("Über Königsblau"), action: #selector(about), keyEquivalent: "")
        appMenu.addItem(withTitle: L("Signaturkarte bearbeiten …"),action:#selector(editCard),keyEquivalent:"")
        appMenu.addItem(withTitle: L("Impressum und Datenschutz …"), action: #selector(showLegal), keyEquivalent: "")
        appMenu.addItem(withTitle: L("Kurzfilm ansehen"), action: #selector(showIntro), keyEquivalent: "")
        appMenu.addItem(withTitle:L("Anleitungsfilm ansehen"),action:#selector(showGuide),keyEquivalent:"?")
        appMenu.addItem(.separator())
        appMenuItem.submenu = appMenu
        menu.addItem(appMenuItem)
        NSApp.mainMenu = menu

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 620, height: 490),
                          styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        window.title = "Königsblau"
        window.isReleasedWhenClosed = false
        window.contentView = root
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        root.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: root.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: root.trailingAnchor, constant: -28),
            stack.topAnchor.constraint(equalTo: root.topAnchor, constant: 25)
        ])

        let heading=headerTitle
        heading.font = .systemFont(ofSize:24,weight:.semibold)
        picker.isBordered=false
        picker.wantsLayer=true
        picker.layer?.cornerRadius=11
        picker.widthAnchor.constraint(equalToConstant:222).isActive=true
        picker.heightAnchor.constraint(equalToConstant:50).isActive=true
        picker.target=self; picker.action=#selector(pickInk)
        picker.setAccessibilityLabel(L("Tintenfarbe auswählen"))
        let header=NSStackView(views:[heading,picker])
        header.spacing=10
        stack.addArrangedSubview(header)
        intro.textColor = .secondaryLabelColor
        stack.addArrangedSubview(intro)
        intro.widthAnchor.constraint(equalTo:stack.widthAnchor).isActive=true
        cardButton.title=L("Signaturkarte öffnen")
        cardButton.target=self;cardButton.action=#selector(openCard)
        cardButton.bezelStyle = .rounded;cardButton.controlSize = .large
        cardButton.bezelColor = .systemBlue
        cancelCard.title=L("Abbrechen");cancelCard.target=self;cancelCard.action=#selector(stopCard)
        cardRow.addArrangedSubview(cardButton)
        cardRow.addArrangedSubview(NSButton(title:L("Gespeicherte Karte auswählen …"),target:self,action:#selector(importCard)))
        cardRow.addArrangedSubview(cancelCard)
        stack.addArrangedSubview(cardRow)
        drop.translatesAutoresizingMaskIntoConstraints = false
        drop.appearanceChanged = { [weak self] in self?.updatePickerColors() }
        drop.onDrop = { [weak self] in self?.enqueue($0) }
        stack.addArrangedSubview(drop)
        drop.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        drop.heightAnchor.constraint(equalToConstant: 135).isActive = true
        dropTitle.font = .systemFont(ofSize:17,weight:.medium)
        dropHint.font = .systemFont(ofSize:12)
        dropHint.textColor = .secondaryLabelColor
        previewImage.imageScaling = .scaleProportionallyUpOrDown
        previewImage.widthAnchor.constraint(equalToConstant:240).isActive=true
        previewImage.heightAnchor.constraint(equalToConstant:66).isActive=true
        initialsImage.imageScaling = .scaleProportionallyUpOrDown
        initialsImage.widthAnchor.constraint(equalToConstant:102).isActive = true
        initialsImage.heightAnchor.constraint(equalToConstant:66).isActive = true
        separator.boxType = .separator
        separator.widthAnchor.constraint(equalToConstant:1).isActive = true
        separator.heightAnchor.constraint(equalToConstant:44).isActive = true
        previewRow.orientation = .horizontal
        previewRow.alignment = .centerY
        previewRow.spacing = 14
        for view in [previewImage,separator,initialsImage] { previewRow.addArrangedSubview(view) }
        let stampTitle = L("Fehlende Kürzel unten rechts ergänzen")
        stampSwitch.controlSize = .small
        stampSwitch.state = .off
        stampSwitch.target = self
        stampSwitch.action = #selector(toggleStamp)
        stampSwitch.setAccessibilityLabel(stampTitle)
        let stampLabel = NSTextField(labelWithString:stampTitle)
        stampLabel.font = .systemFont(ofSize:12)
        stampRow.spacing = 7
        stampRow.alignment = .centerY
        stampRow.addArrangedSubview(stampSwitch)
        stampRow.addArrangedSubview(stampLabel)
        let dropStack=NSStackView(views:[previewRow,dropTitle,dropHint,stampRow])
        dropStack.orientation = .vertical
        dropStack.spacing = 6
        dropStack.translatesAutoresizingMaskIntoConstraints = false
        drop.addSubview(dropStack)
        NSLayoutConstraint.activate([
            dropStack.centerXAnchor.constraint(equalTo: drop.centerXAnchor),
            dropStack.centerYAnchor.constraint(equalTo: drop.centerYAnchor)
        ])

        resetButton.image = NSImage(systemSymbolName: "trash", accessibilityDescription: nil)
        resetButton.imagePosition = .imageOnly
        resetButton.isBordered = false
        resetButton.contentTintColor = .secondaryLabelColor
        resetButton.setAccessibilityLabel(L("Unterschrift löschen"))
        resetButton.toolTip = L("Unterschrift löschen")
        resetButton.target = self
        resetButton.action = #selector(reset)
        resetButton.translatesAutoresizingMaskIntoConstraints = false
        drop.addSubview(resetButton)
        NSLayoutConstraint.activate([
            resetButton.topAnchor.constraint(equalTo: drop.topAnchor, constant: 6),
            resetButton.trailingAnchor.constraint(equalTo: drop.trailingAnchor, constant: -6),
            resetButton.widthAnchor.constraint(equalToConstant: 30),
            resetButton.heightAnchor.constraint(equalToConstant: 30)
        ])

        let help = NSTextField(labelWithString: L("Probleme?"))
        help.textColor = .secondaryLabelColor
        guideButton.title = L("Hier noch mal der Anleitungsfilm")
        guideButton.isBordered = false
        guideButton.contentTintColor = .linkColor
        guideButton.target = self
        guideButton.action = #selector(showGuide)
        let helpRow = NSStackView(views: [help, guideButton])
        helpRow.spacing = 4
        let centeredHelp = NSStackView(views: [helpRow])
        centeredHelp.orientation = .vertical
        centeredHelp.alignment = .centerX
        stack.addArrangedSubview(centeredHelp)
        centeredHelp.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true

        progress.style = .spinning
        progress.controlSize = .small
        progress.isDisplayedWhenStopped = false
        status.font = .systemFont(ofSize: 13, weight: .medium)
        statusRow.addArrangedSubview(progress)
        statusRow.addArrangedSubview(status)
        statusRow.spacing = 8
        stack.addArrangedSubview(statusRow)

        thumbnails.sizingOptions = []
        stack.addArrangedSubview(thumbnails)
        thumbnails.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        thumbnails.heightAnchor.constraint(equalToConstant: 156).isActive = true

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
        scroll.heightAnchor.constraint(equalToConstant: 65).isActive = true

        foot.font = .systemFont(ofSize: 11)
        foot.textColor = .secondaryLabelColor
        stack.addArrangedSubview(foot)
        foot.widthAnchor.constraint(equalTo: stack.widthAnchor).isActive = true
        do {profile=try Profile.read()} catch {notifySetup(error.localizedDescription)}
        setupState.showIntro = IntroFilm.takeFirstLaunch(
            defaults: .standard, hasProfile: profile != nil,
            reduceMotion: NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        ) && setupState.message.isEmpty
        refresh()
        window.center()
    }
    private var card: Card.Session?
    var cardURL: URL? { card?.url }
    var watch: Timer?
    let cardButton=NSButton()
    let cancelCard=NSButton()
    let cardRow=NSStackView()
    func endCard() {
        watch?.invalidate();watch=nil
        card = nil
    }
    func applicationWillTerminate(_ notification:Notification) {endCard()}
    @objc func stopCard() {
        guard !learning else {return}
        finishCard()
    }
    private func finishCard() {
        endCard()
        setupState.message=""
        setupState.editing=false
        setupState.hadInitials=false
        setupState.includeInitials=false
        refresh()
    }
    @objc func editCard() {
        guard pending == 0, !learning, window.attachedSheet == nil else { return }
        setupState.showIntro = false
        guard let profile else { return }
        if profile.preview == nil { openCard(); return }
        guard cardURL == nil else { return }
        setupState.message = ""
        setupState.editing = true
        setupState.hadInitials = profile.initials != nil
        setupState.includeInitials = setupState.hadInitials
        refresh()
    }

    private func removeInitials() {
        guard var saved = profile, saved.initials != nil, cardURL == nil else { return }
        let alert = NSAlert()
        alert.messageText = L("Wirklich löschen?")
        alert.informativeText = L("Nur das Kürzel wird aus Königsblau entfernt. Deine Unterschrift und deine PDFs bleiben erhalten.")
        let cancel = alert.addButton(withTitle:L("Abbrechen"))
        cancel.keyEquivalent = "\u{1b}"
        alert.window.defaultButtonCell = cancel.cell as? NSButtonCell
        alert.addButton(withTitle:L("Kürzel löschen")).hasDestructiveAction = true
        guard alert.runModal() == .alertSecondButtonReturn else { return }
        do {
            saved.initials = nil
            try Profile.save(saved)
            profile = saved
            results.clear()
            stopCard()
        } catch { notifySetup(error.localizedDescription) }
    }

    @objc func openCard() {
        guard !learning, pending == 0, profile?.image == nil || setupState.editing else { return }
        if setupState.removingInitials { removeInitials(); return }
        guard !setupState.editing || setupState.includeInitials else { return }
        setupState.message=""
        do {
            guard let preview=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Preview") else {throw Problem(L("Apple Vorschau ist zum Einrichten erforderlich."))}
            if card == nil {
                let panel = NSSavePanel()
                panel.allowedContentTypes = [.pdf]
                panel.nameFieldStringValue = L("Signaturkarte.pdf")
                panel.message = L("Wähle einen privaten, lokalen Ordner. Die Karte bleibt dort, bis du sie selbst löschst.")
                panel.prompt = L("Sichern und öffnen")
                guard panel.runModal() == .OK, let file = panel.url else { return }
                card = try Card.create(at: file, darkMode: window.effectiveAppearance.usesDarkColors,
                                       includeInitials: setupState.includeInitials, addingOnly: setupState.editing)
            }
            guard let session = card else { return }
            refresh()
            let configuration = NSWorkspace.OpenConfiguration()
            configuration.addsToRecentItems = false
            NSWorkspace.shared.open([session.url],withApplicationAt:preview,configuration:configuration) { [weak self] _,error in
                DispatchQueue.main.async {
                    guard let self, self.card === session else { return }
                    if let error { self.endCard(); self.refresh(); self.notifySetup(error.localizedDescription); return }
                    self.watchCard()
                }
            }
        } catch { endCard(); refresh(); notifySetup(error.localizedDescription) }
    }

    @objc func importCard() {
        guard !learning, pending == 0, profile?.image == nil || setupState.editing,
              !setupState.editing || setupState.includeInitials else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.pdf]
        panel.allowsMultipleSelection = false
        panel.message = L("Wähle die ausgefüllte Signaturkarte oder die in Vorschau gesicherte Kopie.")
        guard panel.runModal() == .OK, let file = panel.url else { return }
        do {
            card = try Card.Session(file)
            setupState.message = ""
            refresh()
            watchCard()
            enqueue([file])
        } catch { notifySetup(error.localizedDescription) }
    }

    private func watchCard() {
        watch?.invalidate()
        watch = Timer.scheduledTimer(withTimeInterval:0.65,repeats:true) { [weak self] _ in self?.checkCard() }
    }

    func checkCard() {
        guard !learning, let card, card.savedChanges() else { return }
        enqueue([card.url])
    }
    func refresh() {
        let waiting=cardURL != nil
        setupState.waiting=waiting
        let configuring = profile == nil || setupState.editing
        let content:NSView = configuring ? onboarding : root
        if window.contentView !== content {
            window.contentView=content
            if configuring { window.setContentSize(NSSize(width:620,height:500)) }
        }
        guard !configuring else {return}
        updateColor()
        let hasPreview = previewImage.image != nil
        previewRow.isHidden = !hasPreview
        cardRow.isHidden = hasPreview
        cardButton.isHidden = hasPreview
        cancelCard.isHidden = !waiting
        cardButton.title=waiting ? L("Signaturkarte öffnen") : L("Vorschaubild ergänzen")
        headerTitle.stringValue=L("Deine Unterschrift. In")
        dropTitle.stringValue=L("Ein oder mehrere PDFs hierher ziehen")
        status.stringValue=waiting ? L("Warte auf die gespeicherte Signaturkarte …") : ""
        log.string = ""
        fitMainWindow()
    }

    func fitMainWindow() {
        guard window.contentView === root else { return }
        statusRow.isHidden = status.stringValue.isEmpty
        progress.isHidden = pending == 0
        thumbnails.isHidden = results.pages.isEmpty
        scroll.isHidden = log.string.isEmpty
        root.layoutSubtreeIfNeeded()
        // The stack is pinned at the top. Keep the lower margin as rows appear and disappear.
        let height = ceil(root.bounds.maxY - stack.frame.minY) + 24
        if root.bounds.height != height {
            window.setContentSize(NSSize(width: root.bounds.width, height: height))
        }
    }
    @objc func toggleStamp() {
        updateColor()
        fitMainWindow()
    }
    func updateColor() {
        previewImage.image = profile?.image(in: ink)
        initialsImage.image = profile?.initialsImage(in: ink)
        let hasInitials = initialsImage.image != nil
        initialsImage.isHidden = !hasInitials
        separator.isHidden = !hasInitials
        stampRow.isHidden = !hasInitials
        dropHint.isHidden = hasInitials
        if !hasInitials { stampSwitch.state = .off }
        initialsImage.setAccessibilityLabel(L("Kürzel"))
        let label = L("Deine Unterschrift in %@", ink.title)
        previewImage.setAccessibilityLabel(label)
        dropHint.stringValue = previewImage.image == nil
            ? L("Version 2.2 speicherte nur Prüfsummen. Ergänze das Bild mit der Karte.")
            : L("%@ · Ausgabefarbe oben wählen", label)
        intro.stringValue = L("Unterschreibe deine PDFs in Apple Vorschau mit derselben gespeicherten Unterschrift. Sichere sie mit ⌘S. Die Kopien enden auf %@.pdf.", ink.fileSuffix)
        foot.stringValue = L("Nur die auf der Karte gelernte schwarze Unterschrift aus Apple Vorschau wird eingefärbt. Nutze dafür „Unterschreiben“. Andere Apps, Scans, Fotos und digital signierte PDFs werden nicht unterstützt.")
        if hasInitials {
            intro.stringValue = L("Deine schwarze Unterschrift und dein Kürzel aus Apple Vorschau werden automatisch eingefärbt. Die Kopien enden auf %@.pdf.",ink.fileSuffix)
            foot.stringValue = stampSwitch.state == .on
                ? L("Auch unsignierte PDFs erhalten Kürzel. Auf Seiten mit deiner Unterschrift, deinem Kürzel oder einem erkannten Unterschriftenfeld kommt kein Kürzel hinzu. Prüfe besonders Scans.")
                : L("Der Schalter ergänzt ein Kürzel nur auf Seiten ohne deine Unterschrift, dein Kürzel oder ein erkanntes Unterschriftenfeld.")
        }
        let deletion = hasInitials ? L("Unterschrift und Kürzel löschen") : L("Unterschrift löschen")
        resetButton.toolTip = deletion
        resetButton.setAccessibilityLabel(deletion)
        updatePickerColors()
    }
    func updatePickerColors() {
        let color = ink.labelColor(for: drop.effectiveAppearance)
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
            let label=NSMutableAttributedString(string:"●  ",attributes:[.foregroundColor:shade.labelColor(for: picker.effectiveAppearance),.font:NSFont.systemFont(ofSize:23)])
            label.append(NSAttributedString(string:shade.title,attributes:[.font:NSFont.systemFont(ofSize:18,weight:.medium)]))
            item.attributedTitle=label
            menu.addItem(item)
        }
        menu.popUp(positioning:nil,at:NSPoint(x:0,y:picker.isFlipped ? picker.bounds.height+4 : -4),in:picker)
    }
    @objc func setInk(_ sender:NSMenuItem) {
        guard let selected = Ink(rawValue:sender.tag) else { return }
        ink = selected
        selected.save(in:UserDefaults.standard)
        updateColor()
        fitMainWindow()
    }
    @objc func reset() {
        guard pending==0, !learning, profile != nil else {return}
        let alert=NSAlert()
        alert.alertStyle = .warning
        alert.messageText=L("Wirklich löschen?")
        alert.informativeText=L("Deine importierte Unterschrift wird aus der App „Königsblau“ entfernt. Das Vorschaubild und die Prüfsummen werden aus dem lokalen Schlüsselbund gelöscht. Deine Unterschrift in Apple Vorschau und deine PDFs bleiben erhalten.")
        let both = profile?.initials != nil
        if both {
            alert.informativeText = L("Unterschrift und Kürzel werden aus dem lokalen Schlüsselbund entfernt. Apple Vorschau und deine PDFs bleiben unverändert.")
        }
        let cancel=alert.addButton(withTitle:L("Abbrechen"))
        cancel.keyEquivalent="\u{1b}"
        alert.window.defaultButtonCell=cancel.cell as? NSButtonCell
        let delete=alert.addButton(withTitle:both ? L("Unterschrift und Kürzel löschen") : L("Unterschrift löschen"))
        delete.hasDestructiveAction=true
        delete.keyEquivalent=""
        do {
            guard try Profile.deleteIfConfirmed(alert.runModal(),remove:Profile.clear) else {return}
            endCard()
            results.clear()
            stampSwitch.state = .off
            profile=nil
            previewImage.image=nil
            initialsImage.image=nil
            setupState.includeInitials=false
            setupState.editing=false
            setupState.hadInitials=false
            log.string=""
            savedCount=0
            setupState.message=""
            refresh()
        } catch {
            status.stringValue=L("Löschen fehlgeschlagen")
            log.string=error.localizedDescription
            fitMainWindow()
        }
    }

    func application(_ sender: NSApplication, openFiles filenames: [String]) {
        setup()
        setupState.showIntro = false
        enqueue(filenames.map { URL(fileURLWithPath: $0) })
        sender.reply(toOpenOrPrint: .success)
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        window.makeKeyAndOrderFront(nil)
        return true
    }

    // Folder grants are shared only within the current batch. No bookmark is persisted.
    private var outputFolders: [URL: URL] = [:]
    private var cancelledFolders: Set<URL> = []

    private func chooseOutputFolder(_ source: URL) throws -> URL {
        if let folder = outputFolders[source] { return folder }
        let cancelled = Problem(L("Speichern abgebrochen."))
        guard !cancelledFolders.contains(source) else { throw cancelled }
        let panel = NSOpenPanel()
        panel.directoryURL = source
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.canCreateDirectories = true
        panel.prompt = L("Ordner verwenden")
        panel.message = L("Wähle den Ordner für die farbigen PDF-Kopien. Bestätige den vorgeschlagenen Ordner, um sie neben den Originalen zu speichern.")
        guard panel.runModal() == .OK, let folder = panel.url else {
            cancelledFolders.insert(source)
            throw cancelled
        }
        outputFolders[source] = folder
        return folder
    }

    func enqueue(_ urls: [URL]) {
        window.makeKeyAndOrderFront(nil)
        guard !learning,let first=urls.first else {return}
        if first == cardURL {
            // Use the exact bytes accepted by the file watcher, even when Preview saves again.
            guard let snapshot = card?.snapshot else { return }
            learning=true
            let includeInitials = setupState.includeInitials
            let existing = profile
            queue.addOperation { [weak self] in
                let result=Result {try Card.enroll(snapshot,includeInitials:includeInitials,existing:existing)}
                DispatchQueue.main.async {
                    guard let self else {return}
                    defer {self.learning=false}
                    guard self.cardURL == first else {return}
                    self.closeGuide()
                    self.refresh()
                    do {
                        let proposed=try result.get()
                        guard let image=proposed.image(in: self.ink) else {throw Problem(L("Vorschaubild fehlt."))}
                        NSApp.activate(ignoringOtherApps:true)
                        self.window.makeKeyAndOrderFront(nil)
                        let panel=NSAlert()
                        panel.messageText=L("Ist das deine Unterschrift?")
                        panel.informativeText=L("Die App speichert Prüfsummen und dieses kleine Vorschaubild im lokalen Schlüsselbund. Das Bild ist im App-Fenster sichtbar. Mit dem Papierkorb im blauen Feld löschst du beides.")
                        let view=SignaturePreview(image:image)
                        view.frame=NSRect(x:0,y:0,width:240,height:66)
                        if let mark = proposed.initialsImage(in: self.ink) {
                            panel.messageText = L("Unterschrift und Kürzel übernehmen?")
                            panel.informativeText = L("Königsblau speichert beide Bilder und Prüfsummen im lokalen Schlüsselbund. Vorhandene Zeichen werden eingefärbt. Der Schalter ergänzt fehlende Kürzel.")
                            let pair = NSView(frame:NSRect(x:0,y:0,width:354,height:66))
                            let initials = SignaturePreview(image:mark)
                            initials.frame = NSRect(x:252,y:0,width:102,height:66)
                            pair.addSubview(view)
                            pair.addSubview(initials)
                            panel.accessoryView = pair
                            panel.addButton(withTitle:L("Beide übernehmen"))
                        } else {
                            panel.accessoryView=view
                            panel.addButton(withTitle:L("Unterschrift übernehmen"))
                        }
                        panel.addButton(withTitle:L("Karte korrigieren"))
                        guard panel.runModal() == .alertFirstButtonReturn else {
                            self.notifySetup(L("Ändere die Karte in Vorschau und sichere erneut mit ⌘S."))
                            return
                        }
                        guard self.cardURL == first else { return }
                        try Card.validateSnapshot(snapshot, at: first)
                        try Profile.save(proposed)
                        self.results.clear()
                        self.stampSwitch.state = .off
                        self.profile=proposed;self.finishCard()
                    } catch {
                        NSApp.activate(ignoringOtherApps:true)
                        self.window.makeKeyAndOrderFront(nil)
                        self.status.stringValue=L("Signaturkarte prüfen")
                        self.notifySetup(error.localizedDescription)
                    }
                }
            }
            return
        }
        NSApp.activate(ignoringOtherApps:true)
        guard !setupState.editing, cardURL == nil else {
            notifySetup(L("Schließe zuerst die Einrichtung ab oder brich sie ab."))
            return
        }
        guard let profile else {
            notifySetup(L("Richte zuerst deine Unterschrift ein. Lege danach deine PDFs erneut ab."))
            return
        }
        closeGuide()
        var seen = Set<URL>()
        let files = urls.filter { seen.insert($0.standardizedFileURL).inserted }
        if pending == 0 {
            savedCount = 0
            totalCount = 0
            results.clear()
            log.string = ""
        }
        let color = ink
        let addInitials = stampSwitch.state == .on
        stampSwitch.isEnabled = false
        pending += files.count
        totalCount += files.count
        resetButton.isEnabled = false
        progress.startAnimation(nil)
        updateBatchStatus()
        for url in files {
            queue.addOperation { [weak self] in
                let result = Result { try autoreleasepool {
                    try Document(url).convert(url, profile: profile.hashes, initials: profile.initials, addInitials: addInitials, ink: color) { [weak self] source in
                        try DispatchQueue.main.sync {
                            guard let self else { throw CancellationError() }
                            return try self.chooseOutputFolder(source)
                        }
                    }
                }}
                DispatchQueue.main.async {
                    guard let self else {return}
                    self.pending-=1
                    switch result {
                    case .success(let pages):
                        self.savedCount += 1
                        self.results.pages.append(contentsOf: pages)
                    case .failure(let error):
                        self.append("\(url.lastPathComponent) – \(error.localizedDescription)")
                    }
                    self.updateBatchStatus()
                    self.log.scrollToEndOfDocument(nil)
                }
            }
        }
    }
    func updateBatchStatus() {
        if pending > 0 {
            status.stringValue = totalCount == 1 ? L("Verarbeitung läuft …") : L("PDF %ld von %ld wird verarbeitet …", totalCount - pending + 1, totalCount)
        } else {
            outputFolders.removeAll()
            cancelledFolders.removeAll()
            progress.stopAnimation(nil)
            stampSwitch.isEnabled = true
            resetButton.isEnabled = true
            if totalCount == 1 {
                status.stringValue = savedCount == 0 ? L("Keine Kopie erstellt") : L("Eine PDF-Kopie gespeichert")
            } else {
                status.stringValue = L("%ld von %ld PDFs als Kopie gespeichert", savedCount, totalCount)
            }
        }
        fitMainWindow()
    }
    func append(_ text: String) {
        log.string += (log.string.isEmpty ? "" : "\n\n") + text
    }
    private static let repositoryURL = URL(string: "https://github.com/OH-SO-Digital/koenigsblau")!

    @objc private func openRepository() {
        NSWorkspace.shared.open(Self.repositoryURL)
    }

    @objc func about() {
        let alert = NSAlert()
        alert.messageText = "Königsblau"
        let info = Bundle.main.infoDictionary ?? [:]
        let version = info["CFBundleShortVersionString"] as? String ?? "–"
        let build = info["CFBundleVersion"] as? String ?? "–"
        alert.informativeText = """
        Version \(version) (Build \(build))

        \(L("Anbieterin und Rechteinhaberin"))
        © 2026 OH-SO Digital GmbH

        \(L("Autor"))
        Matthias Schrader

        Apache License 2.0
        \(L("Enthält qpdf, libjpeg-turbo und Sparkle."))
        This software is based in part on the work of the Independent JPEG Group.
        """
        let link = NSButton(title: L("Königsblau auf GitHub"), target: self, action: #selector(openRepository))
        link.isBordered = false
        link.contentTintColor = .linkColor
        link.image = NSImage(systemSymbolName: "arrow.up.right", accessibilityDescription: nil)
        link.imagePosition = .imageTrailing
        link.toolTip = Self.repositoryURL.absoluteString
        link.sizeToFit()
        alert.accessoryView = link
        alert.addButton(withTitle: L("Schließen"))
        alert.addButton(withTitle: L("Impressum und Datenschutz"))
        alert.addButton(withTitle: L("Lizenzen anzeigen"))
        switch alert.runModal() {
        case .alertSecondButtonReturn: showLegal()
        case .alertThirdButtonReturn:
            if let url = Bundle.main.resourceURL {
                NSWorkspace.shared.open(url.appendingPathComponent("Lizenzen"))
            }
        default: break
        }
    }

    @objc func showLegal() {
        let alert = NSAlert()
        alert.messageText = L("Impressum und Datenschutz")
        guard let file = Bundle.main.url(forResource: "Impressum", withExtension: "txt"),
              let body = try? String(contentsOf: file, encoding: .utf8) else {
            alert.informativeText = "OH-SO Digital GmbH · hi@oh-so.com\n\(L("Das Impressum konnte nicht geladen werden."))"
            alert.runModal()
            return
        }
        let pane = NSScrollView(frame: NSRect(x: 0, y: 0, width: 440, height: 330))
        pane.hasVerticalScroller = true
        pane.drawsBackground = false
        let text = NSTextView(frame: NSRect(origin: .zero, size: pane.contentSize))
        text.isEditable = false
        text.drawsBackground = false
        text.autoresizingMask = [.width]
        text.isVerticallyResizable = true
        text.textContainer?.widthTracksTextView = true
        text.textContainer?.lineFragmentPadding = 0
        let content = NSMutableAttributedString()
        for section in body.components(separatedBy: "\n\n") {
            let lines = section.split(separator: "\n", maxSplits: 1)
            guard lines.count == 2 else {
                content.append(NSAttributedString(string: section + "\n\n", attributes: [.font: NSFont.systemFont(ofSize: 13)]))
                continue
            }
            content.append(NSAttributedString(string: lines[0] + "\n", attributes: [.font: NSFont.boldSystemFont(ofSize: 13)]))
            content.append(NSAttributedString(string: lines[1] + "\n\n", attributes: [.font: NSFont.systemFont(ofSize: 13)]))
        }
        content.addAttribute(.foregroundColor, value: NSColor.labelColor, range: NSRange(location: 0, length: content.length))
        let project = (content.string as NSString).range(of: Self.repositoryURL.absoluteString)
        if project.location != NSNotFound {
            content.addAttribute(.link, value: Self.repositoryURL, range: project)
        }
        text.isSelectable = true
        text.linkTextAttributes = [.foregroundColor: NSColor.linkColor,
                                   .underlineStyle: NSUnderlineStyle.single.rawValue]
        text.textStorage?.setAttributedString(content)
        pane.documentView = text
        alert.accessoryView = pane
        let close = alert.addButton(withTitle: L("Schließen"))
        alert.layout()
        alert.window.initialFirstResponder = close
        // NSAlert selects its text view when the modal session begins.
        // Reset the insertion point after focus has been assigned, keeping text copyable.
        RunLoop.main.perform(inModes: [.modalPanel]) {
            text.setSelectedRange(NSRange(location: 0, length: 0))
            pane.contentView.scroll(to: .zero)
            pane.reflectScrolledClipView(pane.contentView)
        }
        alert.runModal()
    }
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard pending > 0 || learning else { return .terminateNow }
        let alert = NSAlert()
        alert.messageText = L("PDF-Verarbeitung läuft noch")
        alert.informativeText = L("Bitte die Verarbeitung abschließen lassen.")
        alert.addButton(withTitle: L("Weiterarbeiten"))
        alert.runModal()
        return .terminateCancel
    }
}

let application = NSApplication.shared
let delegate = AppDelegate()
application.delegate = delegate
application.run()
