# MacTiler

[![CI](https://github.com/mjianqing/MacTiler/actions/workflows/ci.yml/badge.svg)](https://github.com/mjianqing/MacTiler/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
![macOS 13+](https://img.shields.io/badge/macOS-13%2B-black)

macOS 原生菜单栏分屏工具：六种窗口布局、一键重排、拖窗互换，纯 Swift + AppKit + Accessibility 实现，无 Electron，不关闭 SIP。

![MacTiler 界面示意](docs/preview.jpg)

*界面示意：1/4 | 1/4 | 1/2 布局与菜单栏面板*

## 特性

- **六种布局**：铺满 + 五种全竖条分屏，快捷键 `⌃⌥⌘1`–`6` 直选
- **拖窗互换**：按住窗口标题栏拖到另一个可管理窗口上松手，两者位置互换
- **全局快捷键**：重排、切换布局、暂停铺砖，无需打开菜单
- **菜单栏常驻**：状态栏图标随当前布局变化，不占 Dock
- **截图工具**：选区截图 `⌃⌥⌘S`、焦点屏整屏截图 `⌃⌥⌘A`，可复制到剪贴板或保存到桌面
- **自动重排**：可选在窗口增减时按当前布局重新排列

## 布局与快捷键

| 快捷键 | 布局 | 示意 | id |
|--------|------|------|----|
| `⌃⌥⌘1` | 铺满 | 单窗占满工作区 | `maximize` |
| `⌃⌥⌘2` | 两等分 | 50% · 50% | `two-halves` |
| `⌃⌥⌘3` | 三等分 | 1/3 · 1/3 · 1/3 | `three-thirds` |
| `⌃⌥⌘4` | 窄｜窄｜宽 | 25% · 25% · 50% | `quarters-quarters-half` |
| `⌃⌥⌘5` | 宽｜窄｜窄 | 50% · 25% · 25% | `half-quarters-quarters` |
| `⌃⌥⌘6` | 窄｜宽｜窄 | 25% · 50% · 25% | `quarter-half-quarter` |

![MacTiler 六种布局切换示意](docs/layouts-demo.gif)

*六种布局切换示意（`⌃⌥⌘1`–`6`）*

> 铺满模式只把第 1 个可排窗扩展到 100% 工作区，其余窗口保持不动；两等分等布局在单窗时只占对应槽位，另半留空。

其他快捷键：

| 动作 | 快捷键 |
|------|--------|
| 按当前布局重排 | `⌃⌥⌘R` |
| 循环上 / 下一个布局 | `⌃⌥⌘[` / `⌃⌥⌘]` |
| 暂停 / 恢复铺砖 | `⌃⌥⌘P` |
| 选区截图 | `⌃⌥⌘S` |
| 焦点屏整屏截图 | `⌃⌥⌘A` |

截图快捷键可在「截图偏好…」中修改，默认不占用系统截图快捷键 `⌘⇧3/4/5`。

## 安装与运行

### 直接下载

在 [Releases](https://github.com/mjianqing/MacTiler/releases/latest) 下载 `MacTiler-v*-macOS.zip`，解压后把 `MacTiler.app` 拖到 `/Applications`。

- 通用二进制，支持 Apple Silicon 与 Intel Mac，需要 macOS 13+
- 发布包为 ad-hoc 签名，未经 Apple 公证。首次打开如果被系统拦截，请到 **系统设置 → 隐私与安全性** 底部点击 **仍要打开**（或右键 `MacTiler.app` 选择 **打开**）
- 打开后按下方「授权」步骤授予辅助功能权限

### 从源码构建

需要 macOS 13+ 和 Xcode 15+。

```bash
git clone https://github.com/mjianqing/MacTiler.git
cd MacTiler

xcodebuild \
  -project MacTiler.xcodeproj \
  -scheme MacTiler \
  -configuration Release \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  build

open build/Build/Products/Release/MacTiler.app
```

> `project.yml` 保留了 XcodeGen 工程配置；修改配置后可执行 `xcodegen generate` 重新生成工程。用 Xcode 直接运行时，在 Signing & Capabilities 里选择你自己的开发团队即可。

建议把 `MacTiler.app` 拖入 `/Applications` 后再授权，避免每次移动路径都需要重新授权。

### 授权

1. 打开 MacTiler，菜单栏右侧会出现竖条线框图标。
2. 打开 **系统设置 → 隐私与安全性 → 辅助功能**，勾选 **MacTiler**。
3. 如果要使用截图功能，再到 **屏幕录制** 中授权（与辅助功能相互独立）。
4. 若开关已开但仍提示无权限：关闭开关、用 `−` 移除、退出 App 后重新打开并授权；必要时可执行 `tccutil reset Accessibility com.junmaly.mactiler` 后重新授权。

## 拖拽互换

按住窗口标题栏拖动窗口 A，拖到另一个可管理窗口 B 的区域内松手（移动距离 ≥ 约 48pt），两者 frame 互换。边缘拖拽调整大小不会触发互换；暂停铺砖时也不生效。

## 配置与日志

- 偏好设置：`~/Library/Application Support/MacTiler/preferences.json`
- 运行日志：`~/Library/Logs/MacTiler.log`
- Bundle ID：`com.junmaly.mactiler`

## 开发与验证

```bash
# 运行布局引擎离线自测
swift Tools/layout_engine_selftest.swift

# 无签名构建 Release
xcodebuild -project MacTiler.xcodeproj -scheme MacTiler \
  -configuration Release -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO build
```

仓库的 CI 会在 macOS runner 上运行布局自测和无签名构建。

## 项目结构

```text
.
├── Sources/MacTiler/       # App 源码（SwiftUI/AppKit + Accessibility）
├── Resources/              # Info.plist、entitlements
├── Tools/                  # 布局自测与诊断脚本
├── Scripts/package-dmg.sh  # 本地 DMG 打包脚本
├── docs/layouts.svg        # 布局示意图
└── MacTiler.xcodeproj      # Xcode 工程
```

## 许可

[MIT](LICENSE) © 2026 见青