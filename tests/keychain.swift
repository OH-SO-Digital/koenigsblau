import Foundation
import Security

// AC-3. Opt-in integration test. Never address the user's profile or clipboard.
@main struct KeychainTest {
    static func main() throws {
        var test = Profile.query
        test[kSecAttrService as String] = "local.koenigsblau.test." + UUID().uuidString
        test[kSecAttrAccount as String] = "fixture"
        var add = test
        add[kSecValueData as String] = Data("dummy".utf8)
        add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        guard SecItemAdd(add as CFDictionary, nil) == errSecSuccess else {
            throw Problem("Testeintrag konnte nicht angelegt werden.")
        }
        defer { SecItemDelete(test as CFDictionary) }
        let remove = { try Profile.deleteItem(matching: test) }
        _ = try Profile.deleteIfConfirmed(.alertFirstButtonReturn, remove: remove)
        guard SecItemCopyMatching(test as CFDictionary, nil) == errSecSuccess else {
            throw Problem("Testeintrag fehlt nach Abbrechen.")
        }
        _ = try Profile.deleteIfConfirmed(.alertSecondButtonReturn, remove: remove)
        guard SecItemCopyMatching(test as CFDictionary, nil) == errSecItemNotFound else {
            throw Problem("Testeintrag nach Löschen noch vorhanden.")
        }
        try remove()
        print("OK – keychain cancel, delete, verification and repeat")
    }
}
