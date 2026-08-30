import AppKit

// 容器 App 本身不需要界面，只是用来承载 Finder 扩展。
// 保持后台运行，便于系统发现并加载扩展。
let app = NSApplication.shared
app.setActivationPolicy(.accessory)
app.run()
