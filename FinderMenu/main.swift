import AppKit

// 容器 App：双击打开显示配置界面，同时也承载 Finder 扩展。
let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
