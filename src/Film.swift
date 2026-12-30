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
    @State private var player: AVPlayer?
    private static let chapters = [
        (0, "Signaturkarte öffnen"), (5, "Markierungen einblenden"),
        (9, "Unterschrift auswählen"), (14, "Neue Unterschrift erstellen"),
        (25, "Unterschrift platzieren"), (30, "Karte sichern"),
        (34, "Unterschrift übernehmen"), (39, "Weitere PDFs einfärben"),
        (49, "Ergebnis prüfen")
    ]

    var body: some View {
        let height = min(630, (NSScreen.main?.visibleFrame.height ?? 800) - 160)
        VStack(spacing: 0) {
            HStack {
                Menu("Kapitel") {
                    ForEach(Self.chapters, id: \.0) { seconds, title in
                        Button(title) {
                            player?.seek(to: CMTime(seconds: Double(seconds), preferredTimescale: 600),
                                         toleranceBefore: .zero, toleranceAfter: .zero)
                            player?.play()
                        }
                    }
                }.fixedSize()
                Spacer()
                Button("Schließen", action: close).keyboardShortcut(.cancelAction)
            }.padding(12)
            Group {
                if let player {
                    ScreenRecording(player: player)
                } else {
                    Text("Der Anleitungsfilm fehlt in der App.")
                }
            }.frame(width: height * 4 / 3, height: height)
        }
        .onAppear {
            guard let url = Bundle.main.url(forResource: "Anleitung", withExtension: "mp4") else { return }
            player = AVPlayer(url: url)
            player?.play()
        }
        .onDisappear { player?.pause() }
    }
}
