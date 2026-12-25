# WindowBridge 插件市场

本仓库是 **联窗（WindowBridge）** 的官方独立插件市场仓库，托管插件源码、清单与预打包的 `.zip` 发布资产。

## 默认索引地址

```text
https://github.com/Starway-air/WindowBridge-Plugins/releases/latest/download/plugins-index.json
```

联窗主程序「设置 › 插件 › 插件市场」默认读取上述 HTTPS 索引，也支持用户在客户端内切换自定义 HTTPS 源。

## 当前官方插件

| 插件 ID | 名称 | 分类 | 说明 |
| --- | --- | --- | --- |
| `builtin-vdi-keep-local` | VDI 外设检测 | 远程桌面 | 检测深信服占用的 USB 设备，归还本机失败时提醒。 |
| `snowshot-bridge` | SnowShot 专业截图 | 截图与识别 | 通过 MCP 协议联动本机 SnowShot，支持区域截图、滚动长截图、OCR 与翻译。 |
| `virtual-typer` | 剪贴板虚拟敲字 | 输入效率 | 将剪贴板文本逐字输入目标窗口，支持换行处理、字符过滤与速度调节。 |

## 目录结构

```text
plugins/<id>/
  manifest.json    # 插件清单（含市场元数据：category、tags、min_app_version、homepage 等）
  ...              # 插件脚本、图标与说明文档
tools/
  pack-plugins.ps1 # 打包脚本，生成 *.zip 与 plugins-index.json
.github/workflows/
  publish-plugins.yml
```

## 本地打包

```powershell
pwsh -File tools/pack-plugins.ps1
```

默认读取 `plugins/` 目录，排除 `test-*.ps1`，在 `dist/plugins/` 下生成每个插件的 `<id>-<version>.zip` 与 `plugins-index.json`。

## 发布流程

- 手动触发 GitHub Actions 中的 `Publish Plugins` 工作流（可指定 Release 标签），或
- 推送形如 `plugins-v1.0.1` 的标签自动打包并发布到 GitHub Releases。
