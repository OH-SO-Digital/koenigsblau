import AppKit
import SwiftUI

final class SetupState: ObservableObject {
    @Published var waiting = false
    @Published var includeInitials = false
    @Published var editing = false
    @Published var hadInitials = false
    var removingInitials: Bool { editing && hadInitials && !includeInitials }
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
    let choose: () -> Void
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
            step(1, state.editing ? "Kürzel verwalten" : "Signaturkarte in Vorschau öffnen") {
                HStack(spacing: 18) {
                    if state.removingInitials {
                        Button("Kürzel löschen …", role: .destructive, action: open)
                    } else {
                        Button("Signaturkarte öffnen", action: open)
                            .buttonStyle(OpenCardStyle())
                            .keyboardShortcut(.defaultAction)
                            .disabled(state.editing && !state.includeInitials)
                            .opacity(state.editing && !state.includeInitials ? 0.45 : 1)
                    }
                    Toggle(isOn: $state.includeInitials) {
                        Text("Kürzel").foregroundStyle(state.includeInitials ? Color.primary : Color.secondary)
                    }
                    .toggleStyle(.switch).controlSize(.small)
                    .disabled(state.waiting)
                }
            }
            Divider().padding(.vertical, 18)
            let detailTitle: LocalizedStringKey = state.removingInitials ? "Kürzel entfernen"
                : (state.editing ? "Kürzel ergänzen oder ersetzen" : "Unterschrift auswählen, einsetzen und bestätigen")
            step(2, detailTitle) {
                if state.editing && !state.includeInitials {
                    if state.hadInitials {
                        Text("Bestätige das Löschen, um nur das Kürzel zu entfernen. Deine Unterschrift bleibt erhalten.")
                    } else {
                        Text("Schalte „Kürzel“ ein und öffne die Karte. Deine Unterschrift bleibt erhalten.")
                    }
                } else {
                    HStack(alignment: .top, spacing: 8) {
                        if let icon = state.preview {
                            Image(nsImage: icon).resizable().frame(width: 32, height: 32)
                                .accessibilityHidden(true)
                        }
                        if state.includeInitials {
                            Text("Nutze für dein Kürzel in der Apple-Vorschau-App unter „Unterschreiben“ eine eigene schwarze Unterschrift.")
                        } else {
                            Text("Klicke in der Apple-Vorschau-App auf „Unterschreiben“ und wähle deine schwarze Unterschrift aus.")
                        }
                    }
                    if state.editing {
                        Text("Ziehe nur dein Kürzel nach rechts. Sichere mit **⌘S** und bestätige in Königsblau.")
                    } else if state.includeInitials {
                        Text("Unterschrift links, Kürzel rechts. Sichere mit **⌘S** und bestätige beide in Königsblau.")
                    } else {
                        Text("Ziehe sie ins linke Feld und sichere mit **⌘S**. Bestätige dann in Königsblau.")
                    }
                }
                if !state.message.isEmpty {
                    Text(state.message).font(.callout).foregroundStyle(.primary)
                }
                if !state.editing || state.includeInitials {
                    HStack(spacing: 8) {
                        if state.waiting { Text("Als Kopie gesichert?").foregroundStyle(.secondary) }
                        Button("Gespeicherte Karte auswählen …", action: choose).buttonStyle(.link)
                    }.font(.callout)
                }
            }
            Spacer(minLength: 12)
            HStack {
                Button { state.playing = true } label: {
                    Label("Anleitungsfilm ansehen", systemImage: "play.circle")
                }.buttonStyle(.link)
                Spacer()
                if state.waiting || state.editing {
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
