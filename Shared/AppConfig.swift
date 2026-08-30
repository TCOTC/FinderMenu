import Foundation

enum AppConfig {
    static let keyNewTxt = "newDocument.txt"
    static let keyNewMd = "newDocument.md"
    static let keyOpenVSCode = "openWith.vscode"
    static let keyOpenZed = "openWith.zed"
    static let keyOpenCursor = "openWith.cursor"
    static let keyOpenTerminal = "openWith.terminal"

    static let allKeys = [
        keyNewTxt, keyNewMd,
        keyOpenVSCode, keyOpenZed, keyOpenCursor, keyOpenTerminal,
    ]

    // 不使用 App Group（macOS 15+ 会弹“访问其他 App 数据”的隐私提示），
    // 改为 App 与扩展共享一个普通配置文件。
    private static var configDir: URL {
        // 沙盒内 $HOME 指向各自的容器，必须用系统用户目录获取真实主目录
        if let pw = getpwuid(getuid()), let dir = pw.pointee.pw_dir {
            return URL(fileURLWithPath: String(cString: dir), isDirectory: true)
                .appendingPathComponent(".config/findermenu", isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent(".config/findermenu", isDirectory: true)
    }

    static var configURL: URL {
        configDir.appendingPathComponent("config.json")
    }

    static func isEnabled(_ key: String) -> Bool {
        enabledMap()[key] ?? true
    }

    static func setEnabled(_ enabled: Bool, key: String) {
        var map = enabledMap()
        map[key] = enabled
        save(map)
    }

    static func reset() {
        try? FileManager.default.removeItem(at: configURL)
    }

    private static func enabledMap() -> [String: Bool] {
        guard let data = try? Data(contentsOf: configURL),
              let obj = try? JSONSerialization.jsonObject(with: data),
              let map = obj as? [String: Bool] else { return [:] }
        return map
    }

    private static func save(_ map: [String: Bool]) {
        do {
            try FileManager.default.createDirectory(at: configDir, withIntermediateDirectories: true)
            let data = try JSONSerialization.data(withJSONObject: map, options: [.prettyPrinted])
            try data.write(to: configURL, options: .atomic)
        } catch {
            NSLog("[FinderMenu] 保存配置失败: %@", error.localizedDescription)
        }
    }
}
