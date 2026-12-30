import SwiftUI

final class ResultPages: ObservableObject {
    @Published var pages: [SavedPage] = []
    @Published var selected: SavedPage?

    func clear() {
        selected = nil
        pages = []
    }
}

// A serial renderer keeps PDF work off the main thread. Only visible pages request a bitmap.
private actor PageRenderer {
    static let shared = PageRenderer()
    func render(_ page: SavedPage, size: CGFloat) -> NSImage? {
        guard !Task.isCancelled else { return nil }
        return autoreleasepool { page.thumbnail(size: size) }
    }
}

private struct PageImage: View {
    let page: SavedPage
    let size: CGFloat
    @State private var image: NSImage?
    @State private var failed = false

    var body: some View {
        Group {
            if let image {
                Image(nsImage: image).resizable().scaledToFit()
                    .background(.white)
                    .overlay(Rectangle().strokeBorder(.black.opacity(0.12)))
                    .shadow(color: .black.opacity(0.12), radius: 3, y: 2)
            } else if failed {
                Text(L("Vorschau nicht verfügbar")).font(.caption).foregroundStyle(.secondary)
            } else {
                ProgressView().controlSize(.small)
            }
        }
        .task(id: page) {
            let result = await PageRenderer.shared.render(page, size: size)
            guard !Task.isCancelled else { return }
            image = result
            failed = result == nil
        }
    }
}

struct ResultPagesView: View {
    @ObservedObject var results: ResultPages

    private func tile(_ page: SavedPage, single: Bool) -> some View {
        let name = page.file.lastPathComponent
        let number = L("Seite %ld von %ld", page.number, page.total)
        let signatureCount = page.signatures == 1 ? L("1 Unterschrift") : L("%ld Unterschriften", page.signatures)
        let caption = [
            page.signatures > 0 ? signatureCount : nil,
            page.addedInitials ? L("Kürzel ergänzt") :
                (page.initials > 0 ? (page.initials == 1 ? L("1 Kürzel") : L("%ld Kürzel", page.initials)) : nil)
        ].compactMap { $0 }.joined(separator: " · ")
        return Button { results.selected = page } label: {
            let layout = single ? AnyLayout(HStackLayout(spacing: 18)) : AnyLayout(VStackLayout(spacing: 7))
            layout {
                PageImage(page: page, size: 320)
                    .frame(width: single ? 138 : 144, height: single ? 124 : 84)
                VStack(alignment: single ? .leading : .center, spacing: single ? 5 : 2) {
                    Text(name).font(.system(size: single ? 13 : 12, weight: .medium))
                        .lineLimit(1).truncationMode(.middle)
                    Text(single ? "\(number) · \(caption) in \(page.ink.title)" : number)
                        .font(.system(size: 12)).foregroundStyle(.secondary)
                    if !single {
                        Text(caption).font(.system(size: 11)).lineLimit(1).minimumScaleFactor(0.85)
                            .foregroundStyle(Color.accentColor)
                    }
                    if single {
                        Label(L("Seite vergrößern"), systemImage: "plus.magnifyingglass")
                            .foregroundStyle(Color.accentColor).padding(.top, 4)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: single ? .leading : .center)
            .padding(.horizontal, 8).padding(.vertical, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help("\(name) · \(number) · \(L("Seite vergrößern"))")
        .accessibilityLabel("\(name), \(number), \(caption) in \(page.ink.title). \(L("Seite vergrößern"))")
    }

    var body: some View {
        Group {
            if results.pages.count == 1, let page = results.pages.first {
                tile(page, single: true).id(page)
            } else {
                ScrollView {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 10) {
                        ForEach(results.pages) { page in tile(page, single: false) }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(item: $results.selected) { page in
            VStack(spacing: 12) {
                Text(page.file.lastPathComponent).font(.headline).lineLimit(1).truncationMode(.middle)
                PageImage(page: page, size: 1400).frame(maxWidth: .infinity, maxHeight: .infinity)
                HStack {
                    Text(L("Seite %ld von %ld", page.number, page.total)).foregroundStyle(.secondary)
                    Spacer()
                    Button(L("Schließen")) { results.selected = nil }.keyboardShortcut(.cancelAction)
                }
            }
            .padding(20).frame(width: 550, height: 570)
        }
    }
}
