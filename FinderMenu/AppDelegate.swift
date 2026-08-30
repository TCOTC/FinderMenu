import Cocoa

final class AppDelegate: NSObject, NSApplicationDelegate {

    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        showWindow()
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showWindow()
        }
        return true
    }

    private func showWindow() {
        if let window {
            window.makeKeyAndOrderFront(nil)
            return
        }

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)

        stack.addArrangedSubview(sectionLabel("新建文档"))
        stack.addArrangedSubview(checkbox("txt", key: AppConfig.keyNewTxt))
        stack.addArrangedSubview(checkbox("md", key: AppConfig.keyNewMd))

        stack.addArrangedSubview(sectionLabel("打开方式"))
        stack.addArrangedSubview(checkbox("VS Code", key: AppConfig.keyOpenVSCode))
        stack.addArrangedSubview(checkbox("Zed", key: AppConfig.keyOpenZed))
        stack.addArrangedSubview(checkbox("Cursor", key: AppConfig.keyOpenCursor))
        stack.addArrangedSubview(checkbox("终端", key: AppConfig.keyOpenTerminal))

        let reset = NSButton(title: "恢复默认", target: self, action: #selector(resetAll))
        reset.bezelStyle = .rounded
        stack.addArrangedSubview(reset)

        let window = NSWindow(
            contentRect: .zero,
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "FinderMenu 设置"
        window.contentView = stack
        let fitting = stack.fittingSize
        window.setContentSize(NSSize(width: max(320, fitting.width), height: fitting.height))
        window.center()
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        self.window = window
    }

    private func sectionLabel(_ text: String) -> NSTextField {
        let label = NSTextField(labelWithString: text)
        label.font = NSFont.boldSystemFont(ofSize: 13)
        return label
    }

    private func checkbox(_ title: String, key: String) -> NSButton {
        let button = NSButton(checkboxWithTitle: title, target: self, action: #selector(toggle(_:)))
        button.identifier = NSUserInterfaceItemIdentifier(key)
        button.state = AppConfig.isEnabled(key) ? .on : .off
        return button
    }

    @objc private func toggle(_ sender: NSButton) {
        guard let key = sender.identifier?.rawValue else { return }
        AppConfig.setEnabled(sender.state == .on, key: key)
    }

    @objc private func resetAll() {
        let defaults = UserDefaults(suiteName: AppConfig.suiteName)
        for key in AppConfig.allKeys {
            defaults?.removeObject(forKey: key)
        }
        for subview in window?.contentView?.subviews ?? [] {
            guard let button = subview as? NSButton,
                  let key = button.identifier?.rawValue,
                  AppConfig.allKeys.contains(key) else { continue }
            button.state = .on
        }
    }
}
