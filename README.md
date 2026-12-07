# Keyboard Mic Probe

一个最小的 iOS 键盘扩展实验工程：在键盘扩展里放一个 `WKWebView`，页面调用 `getUserMedia({audio:true})`，把授权状态和音频采样情况以 JSON 事件显示在键盘页面上，同时用 `os_log` 输出，便于截图和 `sysdiagnose` 取证。

配套文章：[iOS 语音输入法为什么要在键盘里放一个 WKWebView？](https://github.com/AmatsuZero/LastStand/blob/master/content/posts/ios-keyboard-webkit-microphone-boundary/index.md)

## 它能回答什么

- 在给定 iOS build 上，键盘扩展内的 `WKWebView` 能否取得麦克风音频轨道。
- 首次授权提示、设置项、控制中心录音指示、撤销授权后的行为。
- 采集期间能否观察到音频样本（RMS），以及会话的启停时间线。

它**不能**回答：最早支持该路径的 iOS 版本（需要历史版本矩阵）、第三方 App（如 Raycast）的实际实现、iOS 内部跨进程检查的细节。

## 工程结构

```
project.yml                      # xcodegen 配置
App/                             # Host App：安装与操作说明
Keyboard/KeyboardViewController.swift  # 键盘扩展：WKWebView + JS Bridge + os_log
Keyboard/probe.html              # 页面：getUserMedia + AnalyserNode RMS
```

- Bundle ID：`com.amatsuzero.KeyboardMicProbe` / `com.amatsuzero.KeyboardMicProbe.Keyboard`
- 不依赖 App Group 或共享容器：事件直接显示在键盘页面上，并写入 `os_log`（subsystem `com.amatsuzero.KeyboardMicProbe`，category `probe`）
- 键盘扩展设置 `RequestsOpenAccess = true`

## 构建

```bash
xcodegen generate
open KeyboardMicProbe.xcodeproj
```

或在命令行（替换 UDID）：

```bash
xcodebuild -project KeyboardMicProbe.xcodeproj \
  -scheme KeyboardMicProbe \
  -destination 'platform=iOS,id=<UDID>' \
  DEVELOPMENT_TEAM=<你的团队ID> \
  -allowProvisioningUpdates \
  build
```

仓库不保存任何团队 ID 或签名配置；签名在 Xcode 的 Signing 面板或 `xcodebuild` 命令行里按个人环境指定。

## 运行与取证

1. 安装 Host App 后，到 **设置 > 通用 > 键盘 > 键盘 > 添加新键盘**，启用 **Mic Probe**，并打开**允许完全访问**。
2. 打开备忘录，切到 Mic Probe 键盘，点 **Start Mic**，观察系统提示；允许后对着麦克风说几秒，再点 **Stop**。
3. 键盘页面上的事件列表就是实验记录，也可从 `os_log` 导出。事件包括：
   - `page.ready`、`keyboard.ready`：页面/键盘启动，`secureContext`、`hasFullAccess`、系统版本
   - `getUserMedia.begin/granted/failed`：授权结果、轨道信息
   - `audio.rms`：每秒一次的 RMS 与峰值，确认真有采样
   - `stopped`、`insert.done`：启停与文本插入
4. 真机取证建议同时记录：设备型号、iOS 版本与 build、授权弹窗与设置项截图、`sysdiagnose`（音频路由与进程时间线）。

## 隐私

键盘麦克风会收到说话前后的环境声。仅在自己拥有或已获授权的设备、且告知周围人的前提下运行；日志只记录状态与数值，不上传音频。
