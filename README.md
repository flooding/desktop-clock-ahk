# DesktopClock · 桌面悬浮小时钟

一个基于 AutoHotkey v1 的轻量级桌面悬浮时钟。置顶显示在桌面角落，支持拖动、滚轮调字号、右键菜单调整显示项与透明度，配置自动保存在同目录 `config.ini`。

![AutoHotkey](https://img.shields.io/badge/AutoHotkey-v1.1-blue.svg)
![Platform](https://img.shields.io/badge/platform-Windows-lightgrey.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 功能特性

- **实时时间**：`HH:MM`，可选显示秒数（`HH:MM:SS`）
- **日期与星期**：`yyyy年M月d日 星期X`，可开关
- **悬浮置顶**：无边框窗口，可置顶于所有窗口之上
- **自由拖动**：按住时钟任意位置拖动到桌面任意角落
- **滚轮调字号**：鼠标滚轮即时调整字号（20–160）
- **右键菜单**：字号、透明度、秒数、日期、置顶、位置重置、退出
- **配置持久化**：改动自动写入 `config.ini`，下次启动自动恢复
- **圆角外观**：深色背景 + 圆角区域，视觉干净

## 快速开始

### 依赖

- Windows 系统
- [AutoHotkey v1.1](https://www.autohotkey.com/)（脚本为 v1 语法，不兼容 v2）

### 运行

1. 下载本仓库（或直接下载 `DesktopClock.ahk`）
2. 确保 `DesktopClock.ahk` 与 `time.ico` 在同一目录
3. 双击 `DesktopClock.ahk` 运行

> 首次运行会在脚本同目录自动生成 `config.ini`，无需手动创建。

### 开机自启（可选）

将 `DesktopClock.ahk` 的快捷方式放入 shell:startup 文件夹：

```
Win + R  →  输入 shell:startup  →  回车  →  把快捷方式拖进去
```

## 操作说明

| 操作 | 效果 |
|---|---|
| 按住时钟拖动 | 移动窗口位置，松开后自动保存 |
| 鼠标滚轮向上 / 向下 | 字号增大 / 减小（每次 4，范围 20–160） |
| 右键点击时钟 | 弹出配置菜单 |

### 右键菜单

| 菜单项 | 说明 |
|---|---|
| 字号加大 (+) / 字号减小 (-) | 调整时间字号 |
| 透明度提高 / 透明度降低 | 调整窗口透明度（80–255） |
| 显示秒数 | 切换是否显示秒 |
| 显示日期 | 切换是否显示日期与星期 |
| 窗口置顶 | 切换 AlwaysOnTop |
| 重置到右上角 | 窗口回到屏幕右上角默认位置 |
| 退出 | 保存配置并退出 |

## 配置项

配置保存在同目录 `config.ini` 的 `[Settings]` 段，一般无需手动编辑：

| 键 | 默认值 | 说明 |
|---|---|---|
| `FontSize` | 40 | 时间字号（20–160） |
| `Opacity` | 210 | 窗口透明度（80–255） |
| `ShowSeconds` | 1 | 是否显示秒（1/0） |
| `ShowDate` | 1 | 是否显示日期（1/0） |
| `TopMost` | 1 | 是否置顶（1/0） |
| `PosX` | 屏幕宽 - 230 | 窗口横坐标 |
| `PosY` | 40 | 窗口纵坐标 |

## 集成到 myhotkey

本项目可整体并入已有的 `myhotkey.ahk` 常驻热键脚本，由主进程直接托管时钟窗口，不再单独运行。集成时建议：

- 配置改存注册表 `HKCU\Software\WorkBuddy\MyHotkey\DesktopClock`，避免额外 ini 文件；
- 退出改为「隐藏时钟」，避免 `ExitApp` 结束整个热键脚本。

## 文件结构

```
.
├── DesktopClock.ahk   # 主脚本（AutoHotkey v1）
├── time.ico           # 托盘/快捷方式图标
├── config.ini         # 运行时自动生成（可不提交）
├── LICENSE            # MIT 许可证
└── README.md          # 本说明
```

## 许可证

MIT © flooding
