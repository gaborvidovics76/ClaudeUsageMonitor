// What a version before 2.9.8 left behind and this one no longer uses: the saved sign-in of the
// removed online data source (a Keychain item) and that source's history and log files.
// They are deleted once, at the first start of this version.

import Foundation
import Security

enum Upgrade {
    private static let doneKey = "legacy_signin_removed"

    static func removeLegacySignIn() {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: doneKey) { return }
        // the Keychain item, in both keychains it could live in (data-protection and login keychain)
        for dataProtection in [true, false] {
            let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                        kSecAttrService as String: "ClaudeUsageMonitor",
                                        kSecAttrAccount as String: "claude.ai-oauth",
                                        kSecUseDataProtectionKeychain as String: dataProtection]
            SecItemDelete(query as CFDictionary)
        }
        let fm = FileManager.default
        for name in ["api-history.json", "api.log"] {
            try? fm.removeItem(at: AppInfo.supportDirectory.appendingPathComponent(name))
        }
        defaults.set(true, forKey: doneKey)
        Log.startup("upgrade: the saved sign-in and the files of the removed online source are deleted")
    }
}
