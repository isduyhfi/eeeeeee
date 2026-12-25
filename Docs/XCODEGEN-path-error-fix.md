# XcodeGen `Decoding failed at "path": Nothing found` 修复说明

## 根因

此前两个 target 使用了 `info: properties:` 内联写法，但 XcodeGen 将 target 的 `info` 解码为 Plist 配置时需要 `path`。因此即使所有 `sources.path` 都存在，仍会在解析 `info` 时失败。

## 修复

- 主 App 使用 `info: path: App/Info.plist`。
- ReplayKit 广播扩展使用 `info: path: BroadcastExtension/Info.plist`。
- 将原有启动屏幕、支持方向及 ReplayKit Extension 信息写入对应 plist。
- Ruby 预检现在同时验证每个 target 的 `info.path` 存在。

## 验证边界

已执行 YAML 解析、源码目录检查、Info.plist XML/Plist 检查、Ruby 预检和 ZIP 完整性检查。当前执行环境不是 macOS/Xcode，尚未实际运行 XcodeGen 或 xcodebuild；请在 Codemagic 上验证生成和编译。
