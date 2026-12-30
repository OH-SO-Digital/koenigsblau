import AppKit

private final class Screen: NSView {
    override var isFlipped: Bool {true}
    var route = Film.route(existing:false)
    var index = 0
    var progress:CGFloat = 0
    var scene: Int {route[index]}
    override func draw(_ dirtyRect:NSRect) {Film.draw(scene,progress,index,route.count)}
}

final class Guide: NSView {
    private let screen = Screen(frame:NSRect(x:30,y:131,width:560,height:360))
    private let play = NSButton()
    private let back = NSButton()
    private let next = NSButton()
    private let existing = NSButton(checkboxWithTitle:"Ich habe bereits eine Unterschrift in der Apple-Vorschau-App",target:nil,action:nil)
    private var timer:Timer?
    private var started:TimeInterval = 0
    private var elapsed:TimeInterval = 0
    private var reduced:Bool {NSWorkspace.shared.accessibilityDisplayShouldReduceMotion}
    private var duration:TimeInterval {Double(Film.scenes[screen.scene].seconds)}
    var open:(()->Void)?
    var close:(()->Void)?
    init(canCreate:Bool,waiting:Bool) {
        super.init(frame:NSRect(x:0,y:0,width:620,height:610))
        let heading=NSTextField(labelWithString:canCreate ? "Erstelle deine Signaturkarte" : "So funktioniert Unterschrift Blau")
        heading.font = .systemFont(ofSize:24,weight:.bold)
        heading.frame=NSRect(x:30,y:552,width:550,height:35)
        addSubview(heading)
        existing.target=self;existing.action=#selector(changeRoute)
        existing.sizeToFit()
        existing.frame=NSRect(x:30,y:512,width:ceil(existing.frame.width),height:26)
        addSubview(existing)
        if let preview=NSWorkspace.shared.urlForApplication(withBundleIdentifier:"com.apple.Preview") {
            let icon=NSImageView(image:NSWorkspace.shared.icon(forFile:preview.path))
            icon.frame=NSRect(x:existing.frame.maxX+6,y:existing.frame.midY-17,width:34,height:34)
            icon.imageScaling = .scaleProportionallyUpOrDown
            icon.setAccessibilityElement(false)
            addSubview(icon)
        }
        screen.wantsLayer=true;screen.layer?.cornerRadius=14;screen.layer?.masksToBounds=true
        screen.setAccessibilityElement(true);screen.setAccessibilityRole(.staticText)
        addSubview(screen)
        func button(_ b:NSButton,_ title:String,_ action:Selector,_ x:Int,_ y:Int,_ width:Int) {
            b.title=title;b.target=self;b.action=action;b.bezelStyle = .rounded
            b.controlSize = .large
            b.frame=NSRect(x:x,y:y,width:width,height:38)
            addSubview(b)
        }
        button(back,"‹  Zurück",#selector(previous),24,80,130)
        button(play,"Pause",#selector(toggle),211,80,198)
        button(next,"Weiter  ›",#selector(forward),466,80,130)
        play.keyEquivalent=" "
        let skip=NSButton()
        button(skip,canCreate ? "Film schließen" : "Zurück zur App",#selector(dismiss),24,22,170)
        skip.keyEquivalent="\u{1b}"
        if canCreate {
            let start=NSButton()
            button(start,waiting ? "Zurück zur Signaturkarte" : "Signaturkarte in Vorschau öffnen",#selector(begin),282,22,314)
            start.bezelColor = .systemBlue
        }
    }
    required init?(coder:NSCoder) {fatalError()}
    override func viewDidMoveToWindow() {
        if window == nil {stop()} else {show(0,run:!reduced)}
    }
    private func stop() {
        timer?.invalidate();timer=nil
        play.title = elapsed >= duration ? "Film wiederholen" : "Abspielen"
    }
    private func show(_ index:Int,run:Bool) {
        stop()
        screen.index=index;elapsed=0
        screen.progress = reduced && !run ? 0.92 : 0
        screen.needsDisplay=true
        let info=Film.scenes[screen.scene]
        screen.setAccessibilityLabel("Schritt \(index+1) von \(screen.route.count). \(info.title). \(info.caption)")
        back.isEnabled=index>0;next.isEnabled=index+1<screen.route.count
        play.title="Abspielen"
        if run {start()}
    }
    private func start() {
        started=ProcessInfo.processInfo.systemUptime-elapsed
        play.title="Pause"
        timer=Timer.scheduledTimer(withTimeInterval:1/30,repeats:true){[weak self] _ in self?.tick()}
    }
    private func tick() {
        elapsed=ProcessInfo.processInfo.systemUptime-started
        screen.progress=min(1,elapsed/duration);screen.needsDisplay=true
        if elapsed>=duration {
            if next.isEnabled {show(screen.index+1,run:true)} else {stop()}
        }
    }
    @objc private func toggle() {
        if timer != nil {stop()} else if elapsed>=duration {show(0,run:true)} else {start()}
    }
    @objc private func changeRoute() {
        stop()
        screen.index=0
        screen.route=Film.route(existing:existing.state == .on)
        show(0,run:!reduced)
    }
    private func move(_ offset:Int) {
        guard screen.route.indices.contains(screen.index+offset) else {return}
        let running=timer != nil
        show(screen.index+offset,run:running)
        if !running {screen.progress=0.92;screen.needsDisplay=true}
    }
    @objc private func previous(){move(-1)}
    @objc private func forward(){move(1)}
    @objc private func begin(){stop();open?()}
    @objc private func dismiss(){stop();close?()}
}
