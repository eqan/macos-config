import Foundation
import Security

let data = FileHandle.standardInput.readDataToEndOfFile()
guard let copiedText = String(data: data, encoding: .utf8) else {
    fputs("Clipboard input is not UTF-8 text.\n", stderr)
    exit(2)
}

let password = String(copiedText.filter { !$0.isWhitespace })
guard !password.isEmpty else {
    fputs("Clipboard is empty. Copy the Gmail app password, then run this command again.\n", stderr)
    exit(2)
}

let service = "neomutt-gmail"
let account = "eqan.ahmad123@gmail.com"
let query: [String: Any] = [
    kSecClass as String: kSecClassGenericPassword,
    kSecAttrService as String: service,
    kSecAttrAccount as String: account,
]
let attributes: [String: Any] = [
    kSecValueData as String: Data(password.utf8),
    kSecAttrLabel as String: "NeoMutt Gmail app password on Mac",
]

var status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
if status == errSecItemNotFound {
    var item = query
    attributes.forEach { item[$0.key] = $0.value }
    status = SecItemAdd(item as CFDictionary, nil)
}

guard status == errSecSuccess else {
    fputs("Could not save the Gmail credential to Keychain (status \(status)).\n", stderr)
    exit(1)
}

let clearClipboard = Process()
clearClipboard.executableURL = URL(fileURLWithPath: "/usr/bin/pbcopy")
clearClipboard.standardInput = FileHandle.nullDevice
do {
    try clearClipboard.run()
    clearClipboard.waitUntilExit()
} catch {
    // The Keychain save succeeded; clearing the clipboard is best-effort.
}

print("Gmail app password saved in your login Keychain; clipboard cleared.")
