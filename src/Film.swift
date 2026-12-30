import SwiftUI
import AVKit

private struct ScreenRecording: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = .inline
        view.showsFullScreenToggleButton = true
        view.player = player
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {}

    static func dismantleNSView(_ view: AVPlayerView, coordinator: ()) {
        view.player?.pause()
        view.player = nil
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
