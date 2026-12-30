import SwiftUI
import AVKit

private struct ScreenRecording: NSViewRepresentable {
    let player: AVPlayer
    var controls = true

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = controls ? .inline : .none
        view.showsFullScreenToggleButton = controls
        view.player = player
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {}

    static func dismantleNSView(_ view: AVPlayerView, coordinator: ()) {
        view.player?.pause()
        view.player = nil
    }
}

struct IntroFilm: View {
    let close: () -> Void
    @State private var player = AVPlayer()

    static func takeFirstLaunch(defaults: UserDefaults, hasProfile: Bool, reduceMotion: Bool) -> Bool {
        let key = "introSeen"
        guard !defaults.bool(forKey: key) else { return false }
        defaults.set(true, forKey: key)
        return !hasProfile && !reduceMotion
    }

    static func url(dark: Bool) -> URL? {
        Bundle.main.url(forResource: dark ? "Intro-Dark" : "Intro", withExtension: "mp4")
    }

    private func play(dark: Bool) {
        guard let url = Self.url(dark: dark) else { close(); return }
        guard (player.currentItem?.asset as? AVURLAsset)?.url != url else { return }
        MovieView.switchMovie(player, to: url)
        player.play()
    }

    var body: some View {
        VStack(spacing: 0) {
            ScreenRecording(player: player, controls: false)
                .frame(width: 620, height: 388)
                .accessibilityLabel(L("Deine Unterschrift. In deinem Blau."))
            Button(L("Überspringen"), action: close)
                .keyboardShortcut(.cancelAction)
                .controlSize(.large)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: 620, height: 486)
        .onReceive(NSApplication.shared.publisher(for: \.effectiveAppearance)) { appearance in
            play(dark: appearance.usesDarkColors)
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)) { note in
            if let item = note.object as? AVPlayerItem, item === player.currentItem { close() }
        }
        .onReceive(NotificationCenter.default.publisher(for: .AVPlayerItemFailedToPlayToEndTime)) { note in
            if let item = note.object as? AVPlayerItem, item === player.currentItem { close() }
        }
        .onDisappear { player.pause() }
    }
}

struct MovieView: View {
    let close: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    @State private var player: AVPlayer?

    private func loadMovie() {
        let name = colorScheme == .dark ? "Anleitung-Dark" : "Anleitung"
        guard let url = Bundle.main.url(forResource: name, withExtension: "mp4") else {
            player?.pause()
            player = nil
            return
        }
        if let player {
            Self.switchMovie(player, to: url)
        } else {
            let created = AVPlayer(url: url)
            player = created
            created.play()
        }
    }

    static func switchMovie(_ player: AVPlayer, to url: URL) {
        let position = player.currentTime()
        let playing = player.timeControlStatus != .paused
        player.replaceCurrentItem(with: AVPlayerItem(url: url))
        if position.isNumeric { player.seek(to: position, toleranceBefore: .zero, toleranceAfter: .zero) }
        if playing { player.play() }
    }

    private static let chapters = [
        (0, L("Signaturkarte öffnen")), (5, L("Markierungen einblenden")),
        (9, L("Unterschrift auswählen")), (14, L("Neue Unterschrift erstellen")),
        (25, L("Unterschrift platzieren")), (30, L("Karte sichern")),
        (34, L("Unterschrift übernehmen")), (39, L("Weitere PDFs einfärben")),
        (49, L("Ergebnis prüfen"))
    ]

    var body: some View {
        let height = min(630, (NSScreen.main?.visibleFrame.height ?? 800) - 160)
        VStack(spacing: 0) {
            HStack {
                Menu(L("Kapitel")) {
                    ForEach(Self.chapters, id: \.0) { seconds, title in
                        Button(title) {
                            player?.seek(to: CMTime(seconds: Double(seconds), preferredTimescale: 600),
                                         toleranceBefore: .zero, toleranceAfter: .zero)
                            player?.play()
                        }
                    }
                }.fixedSize()
                Spacer()
                Button(L("Schließen"), action: close).keyboardShortcut(.cancelAction)
            }.padding(12)
            Group {
                if let player {
                    ScreenRecording(player: player)
                } else {
                    Text(L("Der Anleitungsfilm fehlt in der App."))
                }
            }.frame(width: height * 4 / 3, height: height)
        }
        .onAppear { loadMovie() }
        .onChange(of: colorScheme) { _ in loadMovie() }
        .onDisappear { player?.pause() }
    }
}
