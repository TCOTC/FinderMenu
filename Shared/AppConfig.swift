import Foundation

enum AppConfig {
    static let suiteName = "group.local.findermenu"

    static let keyNewTxt = "menu.newDocument.txt"
    static let keyNewMd = "menu.newDocument.md"
    static let keyOpenVSCode = "menu.openWith.vscode"
    static let keyOpenZed = "menu.openWith.zed"
    static let keyOpenCursor = "menu.openWith.cursor"
    static let keyOpenTerminal = "menu.openWith.terminal"

    static let allKeys = [
        keyNewTxt, keyNewMd,
        keyOpenVSCode, keyOpenZed, keyOpenCursor, keyOpenTerminal,
    ]

    static func isEnabled(_ key: String) -> Bool {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return true }
        if defaults.object(forKey: key) == nil { return true }
        return defaults.bool(forKey: key)
    }

    static func setEnabled(_ enabled: Bool, key: String) {
        UserDefaults(suiteName: suiteName)?.set(enabled, forKey: key)
    }
}
