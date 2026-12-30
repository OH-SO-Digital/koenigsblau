import AppKit
import Sparkle

// AC-10. Never start a network search. Exercise the real AppKit menu and titlebar.
@main
struct UpdateCheck {
    @MainActor static func main() {
        let compare = SUStandardVersionComparator()
        precondition(compare.compareVersion("39", toVersion: "39") == .orderedSame)
        precondition(compare.compareVersion("40", toVersion: "39") == .orderedDescending)
        precondition(compare.compareVersion("38", toVersion: "39") == .orderedAscending)
        print("OK – Sparkle version checks for older, equal and newer builds")
        _ = NSApplication.shared
        let window = NSWindow(contentRect: NSMakeRect(0, 0, 620, 350), styleMask: [.titled],
                              backing: .buffered, defer: false)
        let menu = NSMenu()
        let updates = Updates()
        updates.start(in: window, menu: menu)
        precondition(menu.items.map(\.title) == ["Nach Updates suchen …"])
        updates.showReminder(version: "2.4")
        updates.showReminder(version: "2.4")
        precondition(window.titlebarAccessoryViewControllers.count == 1)
        let button = window.titlebarAccessoryViewControllers[0].view as! NSButton
        precondition(button.title == "Update verfügbar" && button.action == menu.items[0].action)
        precondition(button.toolTip?.contains("2.4") == true && button.target === updates)
        updates.standardUserDriverWillFinishUpdateSession()
        precondition(window.titlebarAccessoryViewControllers.isEmpty)
        print("OK – AC-10 private menu, one update reminder and dismissal")
    }
}
