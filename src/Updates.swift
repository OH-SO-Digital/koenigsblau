import AppKit
import Sparkle

@MainActor
final class Updates: NSObject, @preconcurrency SPUStandardUserDriverDelegate, NSMenuItemValidation {
    private var controller: SPUStandardUpdaterController?
    private weak var window: NSWindow?
    private var reminder: NSTitlebarAccessoryViewController?

    func start(in window: NSWindow, menu: NSMenu) {
        self.window = window
        menu.addItem(withTitle: L("Nach Updates suchen …"), action: #selector(check), keyEquivalent: "").target = self
        // Private builds have no feed. Never start Sparkle or prompt for access in these builds.
        guard Bundle.main.object(forInfoDictionaryKey: "SUFeedURL") != nil else { return }
        let driver = SPUStandardUpdaterController(startingUpdater: false, updaterDelegate: nil, userDriverDelegate: self)
        controller = driver
        driver.updater.userAgentString = "Koenigsblau"
        driver.startUpdater()
        menu.addItem(withTitle: L("Automatisch nach Updates suchen"), action: #selector(toggle), keyEquivalent: "").target = self
    }

    func validateMenuItem(_ item: NSMenuItem) -> Bool {
        if item.action == #selector(toggle) {
            item.state = controller?.updater.automaticallyChecksForUpdates == true ? .on : .off
            return controller != nil
        }
        return controller?.updater.canCheckForUpdates ?? true
    }

    @objc private func toggle() {
        guard let updater = controller?.updater else { return }
        updater.automaticallyChecksForUpdates.toggle()
    }

    @objc private func check() {
        guard let controller else {
            let alert = NSAlert()
            alert.messageText = L("Private Testversion")
            alert.informativeText = L("Die Update-Suche ist in dieser Version ausgeschaltet. Installiere neue Testversionen über das bereitgestellte DMG.")
            alert.addButton(withTitle: L("Schließen"))
            alert.runModal()
            return
        }
        controller.checkForUpdates(nil)
    }

    var supportsGentleScheduledUpdateReminders: Bool { true }

    func standardUserDriverShouldHandleShowingScheduledUpdate(_ update: SUAppcastItem,
        andInImmediateFocus immediateFocus: Bool) -> Bool {
        // A closed window cannot show our reminder. Critical fixes get Sparkle's own dialog.
        update.isCriticalUpdate || window?.isVisible != true
    }

    func standardUserDriverWillHandleShowingUpdate(_ handled: Bool, forUpdate update: SUAppcastItem,
                                                   state: SPUUserUpdateState) {
        guard !handled else { return }
        showReminder(version: update.displayVersionString)
    }

    func showReminder(version: String) {
        guard let window, reminder == nil else { return }
        let button = NSButton(title: L("Update verfügbar"), target: self, action: #selector(check))
        button.bezelStyle = .recessed
        button.controlSize = .small
        button.toolTip = L("Königsblau %@ ansehen und installieren", version)
        button.sizeToFit()
        let accessory = NSTitlebarAccessoryViewController()
        accessory.layoutAttribute = .right
        accessory.view = button
        window.addTitlebarAccessoryViewController(accessory)
        reminder = accessory
    }

    func standardUserDriverWillFinishUpdateSession() {
        reminder?.removeFromParent()
        reminder = nil
    }
}
