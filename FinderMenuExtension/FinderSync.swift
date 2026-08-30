import Cocoa
import FinderSync

class FinderSync: FIFinderSync {

    private enum TargetMode {
        case container
        case items
    }

    private var targetMode: TargetMode = .container

    override init() {
        super.init()
        // 监控整个磁盘，让菜单在任意位置的空白处右键都能出现
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/", isDirectory: true)]
        NSLog("[FinderMenu] extension loaded from %@", Bundle.main.bundlePath)
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        switch menuKind {
        case .contextualMenuForContainer:
            targetMode = .container
            return makeMenu()
        case .contextualMenuForItems:
            targetMode = .items
            return makeMenu()
        default:
            return nil
        }
    }

    private func makeMenu() -> NSMenu? {
        let menu = NSMenu(title: "")

        var newItems: [(String, Selector)] = []
        if AppConfig.isEnabled(AppConfig.keyNewTxt) {
            newItems.append(("txt", #selector(createTxt)))
        }
        if AppConfig.isEnabled(AppConfig.keyNewMd) {
            newItems.append(("md", #selector(createMd)))
        }
        if !newItems.isEmpty {
            menu.addItem(submenuItem(title: "新建文档", items: newItems))
        }

        if openTarget() != nil {
            var openItems: [(String, Selector)] = []
            if AppConfig.isEnabled(AppConfig.keyOpenVSCode),
               appURL(bundleID: "com.microsoft.VSCode", name: "Visual Studio Code") != nil {
                openItems.append(("VS Code", #selector(openInVSCode)))
            }
            if AppConfig.isEnabled(AppConfig.keyOpenZed),
               appURL(bundleID: "dev.zed.Zed", name: "Zed") != nil {
                openItems.append(("Zed", #selector(openInZed)))
            }
            if AppConfig.isEnabled(AppConfig.keyOpenCursor),
               appURL(bundleID: "com.todesktop.230313mzl4w4u92", name: "Cursor") != nil {
                openItems.append(("Cursor", #selector(openInCursor)))
            }
            if AppConfig.isEnabled(AppConfig.keyOpenTerminal),
               appURL(bundleID: "com.apple.Terminal", name: "Terminal") != nil {
                openItems.append(("终端", #selector(openInTerminal)))
            }
            if !openItems.isEmpty {
                menu.addItem(submenuItem(title: "打开方式", items: openItems))
            }
        }

        return menu.numberOfItems > 0 ? menu : nil
    }

    private func submenuItem(title: String, items: [(String, Selector)]) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: "")
        for (itemTitle, action) in items {
            submenu.addItem(makeItem(itemTitle, action))
        }
        item.submenu = submenu
        return item
    }

    private func makeItem(_ title: String, _ action: Selector) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = self
        return item
    }

    @objc private func createTxt() {
        createFile(ext: "txt")
    }

    @objc private func createMd() {
        createFile(ext: "md")
    }

    @objc private func openInVSCode() {
        openInApp(bundleID: "com.microsoft.VSCode", name: "Visual Studio Code")
    }

    @objc private func openInZed() {
        openInApp(bundleID: "dev.zed.Zed", name: "Zed")
    }

    @objc private func openInCursor() {
        openInApp(bundleID: "com.todesktop.230313mzl4w4u92", name: "Cursor")
    }

    @objc private func openInTerminal() {
        openInApp(bundleID: "com.apple.Terminal", name: "Terminal")
    }

    private func createFile(ext: String) {
        guard let dir = targetDirectory() else { return }
        var url = dir.appendingPathComponent("新建.\(ext)")
        var i = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = dir.appendingPathComponent("新建 \(i).\(ext)")
            i += 1
        }
        if FileManager.default.createFile(atPath: url.path, contents: Data(), attributes: nil) {
            NSLog("[FinderMenu] created %@", url.path)
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            NSLog("[FinderMenu] failed to create %@", url.path)
        }
    }

    private func targetDirectory() -> URL? {
        // 右键选中单个文件夹时，在文件夹内部创建；其余情况用当前窗口目录
        if targetMode == .items {
            let selected = FIFinderSyncController.default().selectedItemURLs() ?? []
            if selected.count == 1 {
                var isDir: ObjCBool = false
                if FileManager.default.fileExists(atPath: selected[0].path, isDirectory: &isDir), isDir.boolValue {
                    return selected[0]
                }
            }
        }
        return FIFinderSyncController.default().targetedURL()
    }

    private func openTarget() -> URL? {
        // 「打开方式」只对明确的文件夹生效：空白处右键用当前目录，选中单个文件夹用它本身
        if targetMode == .items {
            let selected = FIFinderSyncController.default().selectedItemURLs() ?? []
            if selected.count == 1 {
                var isDir: ObjCBool = false
                if FileManager.default.fileExists(atPath: selected[0].path, isDirectory: &isDir), isDir.boolValue {
                    return selected[0]
                }
            }
            return nil
        }
        return FIFinderSyncController.default().targetedURL()
    }

    private func appURL(bundleID: String, name: String) -> URL? {
        if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: bundleID) {
            return url
        }
        let fallback = URL(fileURLWithPath: "/Applications/\(name).app")
        return FileManager.default.fileExists(atPath: fallback.path) ? fallback : nil
    }

    private func openInApp(bundleID: String, name: String) {
        guard let dir = openTarget(), let app = appURL(bundleID: bundleID, name: name) else { return }
        NSWorkspace.shared.open([dir], withApplicationAt: app, configuration: NSWorkspace.OpenConfiguration(), completionHandler: nil)
        NSLog("[FinderMenu] open %@ with %@", dir.path, name)
    }
}
