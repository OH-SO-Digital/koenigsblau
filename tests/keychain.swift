import Foundation
import Security

// AC-3. Opt-in integration test with two randomly named local records.
@main struct KeychainTest {
    static func main() throws {
        var test = Profile.query
        test[kSecAttrService as String] = "local.koenigsblau.test." + UUID().uuidString
        test[kSecAttrAccount as String] = "fixture"
        var neighbor = test
        neighbor[kSecAttrAccount as String] = "other"
        let bytes = try JSONEncoder().encode(StoredProfile(hashes: [Data([1,2])], preview: Data([3,4])))
        func insert(_ identity: [String:Any]) throws {
            var add = identity
            add[kSecValueData as String] = bytes
            guard SecItemAdd(add as CFDictionary, nil) == errSecSuccess else {
                throw Problem("Testeintrag konnte nicht angelegt werden.")
            }
        }
        func data(_ identity: [String:Any]) throws -> Data? {
            var request = identity
            request[kSecReturnData as String] = true
            var result: CFTypeRef?
            let status = SecItemCopyMatching(request as CFDictionary, &result)
            if status == errSecItemNotFound { return nil }
            guard status == errSecSuccess, let value = result as? Data else {
                throw Problem("Testeintrag konnte nicht gelesen werden.")
            }
            return value
        }
        try insert(neighbor)
        defer { SecItemDelete(neighbor as CFDictionary) }
        try insert(test)
        defer { SecItemDelete(test as CFDictionary) }
        let remove = { try Profile.deleteItem(matching: test) }
        _ = try Profile.deleteIfConfirmed(.alertFirstButtonReturn, remove: remove)
        guard try data(test) == bytes else { throw Problem("Abbrechen hat den Inhalt verändert.") }
        _ = try Profile.deleteIfConfirmed(.alertSecondButtonReturn, remove: remove)
        guard try data(test) == nil else { throw Problem("Testeintrag nach Löschen noch vorhanden.") }
        try remove()
        try insert(test)
        do {
            try Profile.deleteItem(matching: test, delete: { _ in errSecAuthFailed })
            throw Problem("Zugriffsfehler wurde ignoriert.")
        } catch where error.localizedDescription.contains(String(errSecAuthFailed)) {}
        guard try data(test) == bytes else { throw Problem("Abgelehnter Zugriff hat Daten verändert.") }
        let ownerDenied: (CFDictionary) -> OSStatus = { _ in errSecInvalidOwnerEdit }
        do {
            try Profile.deleteItem(matching: test, delete: ownerDenied, update: { _,_ in errSecInvalidOwnerEdit })
            throw Problem("Doppelte Ablehnung wurde ignoriert.")
        } catch where error.localizedDescription.contains("25244") {}
        do {
            try Profile.deleteItem(matching: test, delete: ownerDenied, update: { _,_ in errSecSuccess })
            throw Problem("Erfolg ohne Datenänderung wurde akzeptiert.")
        } catch where error.localizedDescription.contains("weiterhin") {}
        guard try data(test) == bytes else { throw Problem("Unbestätigte Änderung.") }

        // Only the failed deletion is simulated here. The update and reads use macOS.
        try Profile.deleteItem(matching: test, delete: ownerDenied)
        guard try data(test) == Data("null".utf8), try data(neighbor) == bytes,
              try Profile.read(matching: test) == nil else {
            throw Problem("Die Profilwerte wurden nicht gezielt entfernt.")
        }
        var next = StoredProfile(hashes: [Data([8,9])], preview: Data([5,6]))
        next.initials = .init(hashes: [Data([7,8])], preview: Data([5,8]))
        try Profile.save(next, matching: test)
        let saved = try Profile.read(matching: test)
        guard saved?.hashes == next.hashes, saved?.preview == next.preview,
              saved?.initials?.hashes == next.initials?.hashes, saved?.initials?.preview == next.initials?.preview else {
            throw Problem("Neue Einrichtung fehlgeschlagen.")
        }
        next.initials = nil
        try Profile.save(next, matching: test)
        let restored = try Profile.read(matching: test)
        guard restored?.hashes == next.hashes, restored?.preview == next.preview, restored?.initials == nil else {
            throw Problem("Kürzel konnte nicht separat entfernt werden.")
        }
        try remove()
        guard try data(test) == nil, try data(neighbor) == bytes else { throw Problem("Falscher Eintrag.") }
        print("OK – cancel, delete, repeat, auth denial, -25244, failed update, verification, re-enrollment, initials round trip and removal, isolation")
    }
}
