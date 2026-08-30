# FinderMenu

一个用 FinderSync 扩展实现的访达右键菜单增强：在任意位置的**空白处**或**选中文件夹**上右键，都会出现「新建文档」和「打开方式」两个菜单，可以一键新建 `txt` / `md` 文件，或直接用 VS Code / Zed / Cursor / 终端打开当前文件夹。

> macOS 自带的“服务/快速操作”在右键空白处时不会出现，所以这个项目用 Finder 扩展（FinderSync）实现，这也是系统原生支持空白处右键菜单的机制。

## 功能

- 访达空白处右键 → 「新建文档」→ `txt` / `md`
- 选中单个文件夹右键 → 在该文件夹内新建
- 「打开方式」→ `VS Code` / `Zed` / `Cursor` / `终端`，在对应应用或终端中打开当前文件夹（未安装的应用自动隐藏）
- 文件名自动避让重名（`新建.txt`、`新建 2.txt` …）
- 新建后自动在访达中选中文件，方便直接改名
- 双击 `FinderMenu.app` 打开极简配置界面，可勾选各菜单项是否显示（默认全部显示，实时生效）
- 无 Dock 图标，配置完成后可随时关闭窗口

## 环境要求

- macOS 14.0+（在 macOS 26 上开发验证）
- Xcode（含命令行工具）
- [xcodegen](https://github.com/yonaskolb/XcodeGen)：`brew install xcodegen`

## 构建与安装

```bash
git clone <你的仓库地址> && cd FinderMenu
./build.sh
```

脚本会自动：

1. 用 xcodegen 生成 Xcode 工程并构建
2. 自动选择本机的 Apple Development 证书签名（也可用环境变量 `CODE_SIGN_IDENTITY` 指定，例如 `CODE_SIGN_IDENTITY="Apple Development: xxx (TEAMID)" ./build.sh`）
3. 安装到 `/Applications` 并注册、启用 Finder 扩展
4. 重启 Finder

如果右键菜单没有立即出现，在 **系统设置 → 通用 → 登录项与扩展 → Finder 扩展** 中确认 `FinderMenuExtension` 已开启，然后重启访达。

## 使用

在访达任意位置：

- 右键**空白处** → 新建文档 → `txt` / `md`（在当前目录创建）
- 右键**单个文件夹** → 新建文档 → `txt` / `md`（在该文件夹内创建）
- 右键**空白处或单个文件夹** → 打开方式 → `VS Code` / `Zed` / `Cursor` / `终端`（在对应应用中打开该目录）

## 配置

双击 `/Applications/FinderMenu.app` 打开设置窗口，取消勾选即可隐藏对应菜单项；点击「恢复默认」可重新显示全部菜单项。修改后无需重启，下次右键即生效。

配置保存在 `~/.config/findermenu/config.json`，App 与扩展通过文件共享（不使用 App Group，避免 macOS 15+ 的“访问其他 App 数据”隐私弹窗）。

## 卸载

```bash
./uninstall.sh
```

或手动：系统设置中关闭该 Finder 扩展，删除 `/Applications/FinderMenu.app`，重启访达。

## 说明与注意事项

- macOS 26 起系统强制要求扩展启用沙盒，本项目已为 App 与扩展开启沙盒，并附带 `com.apple.security.temporary-exception.files.absolute-path.read-write = /` 例外，以允许在任意目录创建文件、读写配置文件。该配置仅适用于本机/个人分发，不能上架 App Store。
- 在“桌面 / 文稿 / 下载”等受系统保护的目录首次使用时，如果系统弹出权限询问，请点击允许；也可以在 **系统设置 → 隐私与安全性 → 文件与文件夹** 中给 FinderMenuExtension 开启访问。
- 如需避免与其他构建者的扩展冲突，可修改 `project.yml` 中的 `bundleIdPrefix`（默认 `local.findermenu`），改后需同步修改 `build.sh` / `uninstall.sh` 中的 `EXT_ID`。

## 项目结构

```
FinderMenu/
├── FinderMenu/                    # 容器 App（双击打开配置界面）
│   ├── main.swift
│   ├── AppDelegate.swift          # 配置窗口 UI
│   └── FinderMenu.entitlements
├── Shared/
│   └── AppConfig.swift            # 菜单项开关定义与读写（App 与扩展共享）
├── FinderMenuExtension/           # FinderSync 扩展
│   ├── FinderSync.swift           # 菜单、文件创建与打开应用逻辑
│   └── FinderMenuExtension.entitlements
├── project.yml                    # xcodegen 工程定义（唯一配置来源）
├── build.sh                       # 构建 + 安装 + 启用
├── uninstall.sh                   # 卸载
└── README.md
```

## License

[MIT](LICENSE)
