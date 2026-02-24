# DiskVisual

macOS 原生磁盘空间可视化工具，类似 DaisyDisk。使用 Swift/SwiftUI 构建，调用 [gdu-go](https://github.com/dundee/gdu) 进行磁盘扫描。

![macOS](https://img.shields.io/badge/macOS-14.0+-blue) ![Swift](https://img.shields.io/badge/Swift-5.9+-orange)

## 功能

- **Sunburst 旭日图** — 多层环形图展示目录层级，点击下钻，点击中心返回上层
- **文件列表** — 原生 NSTableView，支持单击选择、双击进入目录、右键菜单
- **垃圾箱** — 选中文件移到废纸篓，支持批量操作
- **菜单栏** — 完整的 macOS 菜单栏，支持键盘快捷键

## 依赖

- macOS 14.0+
- [gdu-go](https://github.com/dundee/gdu) — 磁盘使用分析工具

```bash
brew install gdu
```

## 构建

```bash
# Release 构建（默认）
./build.sh

# Debug 构建
./build.sh debug
```

## 运行

```bash
open build/DiskVisual.app
```

## 快捷键

| 快捷键 | 功能 |
|--------|------|
| ⌘O | 打开文件夹 |
| ⌘[ | 返回上层 |
| ⌘] | 回到根目录 |
| ⌘R | 刷新 |
| ⌘⌫ | 移到垃圾箱 |
| ⌘Q | 退出 |

## 项目结构

```
DiskVisual/
├── Models/          # FileNode 数据模型 + gdu JSON 解析器
├── Services/        # 扫描服务 + 废纸篓操作
├── ViewModels/      # 主 ViewModel
├── Views/           # Sunburst 旭日图、文件列表、垃圾箱
└── Utilities/       # 文件大小格式化、配色方案
```

## License

MIT
