import AppKit

// Use the app language chosen by macOS, including per-app language overrides.
func L(_ key: String, _ args: CVarArg...) -> String {
    let format = Bundle.main.localizedString(forKey: key, value: key, table: nil)
    return args.isEmpty ? format : String(format: format, arguments: args)
}

extension NSAppearance {
    var usesDarkColors: Bool { bestMatch(from: [.aqua, .darkAqua]) == .darkAqua }
}
