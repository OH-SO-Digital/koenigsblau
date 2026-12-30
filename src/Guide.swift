import AppKit
import SwiftUI

final class SetupState: ObservableObject {
    @Published var waiting = false
    @Published var message = ""
    @Published var playing = false
    @Published var showIntro = false
    let preview = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.Preview").map {
        NSWorkspace.shared.icon(forFile: $0.path)
    }
}

private struct OpenCardStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 20).frame(height: 38)
            .background(Color(red: 0.02, green: 0.39, blue: 0.86), in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.75 : 1)
    }
}

struct SetupView: View {
    @ObservedObject var state: SetupState
    let open: () -> Void
    let cancel: () -> Void

    private func step<Content: View>(_ number: Int, _ title: LocalizedStringKey,
                                     @ViewBuilder content: () -> Content) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(String(number))
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.blue)
                .frame(width: 30, height: 30)
                .background(Color.blue.opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 12) {
                Text(title).font(.system(size: 18, weight: .semibold))
                    .frame(minHeight: 30).accessibilityAddTraits(.isHeader)
                content()
            }
        }
    }

    var body: some View {
        if state.showIntro {
            IntroFilm { state.showIntro = false }
        } else {
            setup
        }
    }

    private var setup: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Deine Signaturkarte").font(.system(size: 28, weight: .bold))
                .padding(.bottom, 30)
            step(1, "Signaturkarte in Vorschau öffnen") {
                Button("Signaturkarte öffnen", action: open)
                    .buttonStyle(OpenCardStyle())
                    .keyboardShortcut(.defaultAction)
            }
            Divider().padding(.vertical, 24)
            step(2, "Unterschrift auswählen, einsetzen und bestätigen") {
                HStack(alignment: .top, spacing: 8) {
                    if let icon = state.preview {
                        Image(nsImage: icon).resizable().frame(width: 32, height: 32)
                            .accessibilityHidden(true)
                    }
                    Text("Klicke in der Apple-Vorschau-App auf „Unterschreiben“ und wähle deine schwarze Unterschrift aus.")
                }
                Text("Ziehe sie ins blaue Feld und sichere die Karte mit **⌘S**. Bestätige sie dann in der App „Königsblau“.")
                if state.message.isEmpty {
                    if state.waiting {
                        Text("Warte auf die gespeicherte Signaturkarte …")
                            .font(.callout).foregroundStyle(.secondary)
                    }
                } else {
                    Text(state.message).font(.callout).foregroundStyle(.primary)
                }
            }
            Spacer(minLength: 12)
            HStack {
                Button { state.playing = true } label: {
                    Label("Anleitungsfilm ansehen", systemImage: "play.circle")
                }.buttonStyle(.link)
                Spacer()
                if state.waiting {
                    Button("Abbrechen", action: cancel).keyboardShortcut(.cancelAction)
                }
            }.frame(height: 30)
        }
        .font(.system(size: 15)).lineSpacing(3)
        .padding(.horizontal, 36).padding(.vertical, 28)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color(nsColor: .textBackgroundColor))
        .sheet(isPresented: $state.playing) { MovieView { state.playing = false } }
    }
}
