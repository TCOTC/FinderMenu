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
        NSLog("[FinderNewFile] extension loaded from %@", Bundle.main.bundlePath)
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

    private func makeMenu() -> NSMenu {
        let menu = NSMenu(title: "")
        let doc = NSMenuItem(title: "新建文档", action: nil, keyEquivalent: "")
        let submenu = NSMenu(title: "")
        submenu.addItem(makeItem("txt", #selector(createTxt)))
        submenu.addItem(makeItem("md", #selector(createMd)))
        doc.submenu = submenu
        menu.addItem(doc)
        return menu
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

    private func createFile(ext: String) {
        guard let dir = targetDirectory() else { return }
        var url = dir.appendingPathComponent("新建.\(ext)")
        var i = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = dir.appendingPathComponent("新建 \(i).\(ext)")
            i += 1
        }
        if FileManager.default.createFile(atPath: url.path, contents: Data(), attributes: nil) {
            NSLog("[FinderNewFile] created %@", url.path)
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } else {
            NSLog("[FinderNewFile] failed to create %@", url.path)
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
}
