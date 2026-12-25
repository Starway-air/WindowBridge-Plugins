# SnowShot 专业截图（WindowBridge 独立扩展）

通过本机已安装的 **SnowShot** 提供的 MCP 协议（`snow-shot-mcp.exe`），在 WindowBridge 的快捷菜单、轮盘菜单与命令面板中直接调用 SnowShot 的专业截图、滚动长截图、OCR / Markdown 识别、截图翻译与贴图能力。

## 前置条件

1. 本机已安装 SnowShot（默认自动探测注册表、`D:\SnowShot\bin`、`%LOCALAPPDATA%\SnowShot\bin`、`%ProgramFiles%\SnowShot\bin`、`%ProgramFiles(x86)%\SnowShot\bin` 或环境变量 `SNOWSHOT_DIR`）。
2. 在 **SnowShot 设置** 中开启 **MCP 服务**。

## 安装方式

1. 打开 WindowBridge，进入 **设置 › 扩展与插件**。
2. 将整个 `extensions/snowshot-bridge` 文件夹（或其中的 `manifest.json`）拖入扩展安装区域。
3. 安装完成后可在扩展卡片中按需配置：
   - **SnowShot 安装目录**：留空自动探测。
   - **保存格式**：`PNG 无损` / `JPEG` / `WebP`（用于全屏截图并保存）。
   - **未运行时自动启动 SnowShot**：默认开启（通过 `snow-shot-mcp.exe --launch-app` 拉起）。

## 使用方式

启用扩展后，以下 9 个动作会同时出现在 **快捷菜单**、**轮盘菜单** 与 **命令面板（Ctrl+K）** 中：

| 动作 ID | 名称 | 轮盘短标 | 图标 | 调用能力 |
| --- | --- | --- | --- | --- |
| `region_capture` | 区域智能截图 | 截选区 | `scissors` | `snow_shot_screenshot_begin`（全屏可见智能选区） |
| `window_capture_copy` | 截取当前窗口并复制 | 截窗口 | `camera` | `snow_shot_screenshot_direct_capture`（聚焦窗口复制到剪贴板） |
| `fullscreen_capture_save` | 全屏截图并保存 | 截全屏 | `aperture` | `snow_shot_screenshot_direct_capture`（当前显示器自动保存） |
| `scrolling_capture` | 滚动长截图 | 长截图 | `scan-line` | 开启截图会话并尝试进入滚动模式 |
| `ocr_text` | 截图文字识别 OCR | 识文字 | `scan-text` | 开启截图会话并尝试文字 OCR 识别 |
| `ocr_markdown` | 表格 / Markdown 识别 | 识表格 | `logs` | 开启截图会话并尝试 Markdown/表格识别 |
| `translate_screenshot` | 截图翻译 | 截翻译 | `languages` | 开启截图会话并尝试截图翻译 |
| `pin_clipboard` | 剪贴板贴图置顶 | 贴图 | `pin` | `snow_shot_pinned_create`（剪贴板贴图） |
| `open_history` | 打开截图历史 | 截历史 | `folder-open` | `snow_shot_app_action`（打开历史记录） |

## 故障排查与自测

在 PowerShell 中运行自测脚本（仅校验清单、语法与 `-ProbeOnly` 探测，不会拉起截图窗口）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\test-bridge.ps1
```

如果执行时提示未找到 `snow-shot-mcp.exe` 或 MCP 不可用：
- 请确认 SnowShot 安装路径，或在扩展设置中手动填写 `snowshot_dir`。
- 请确认已在 SnowShot 设置中启用 MCP 服务。
