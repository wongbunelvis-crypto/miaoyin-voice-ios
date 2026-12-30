# 喵音变声 · iOS 工程

用 SwiftUI + AVAudioEngine 实现的实时变声 App，与安卓版共用同一套音色参数。

## 目录

- `Sources/`：Swift 源码（界面、变声引擎、音色预设）
- `Support/Info.plist`：应用信息与麦克风权限说明
- `project.yml`：XcodeGen 工程描述，用一条命令生成 `.xcodeproj`
- `.github/workflows/ios-ipa.yml`：在 GitHub 的 macOS 机器上编译并产出 IPA

## 本机没有 Mac 时怎么出 IPA

1. 把整个仓库推到 GitHub（已经推好了）。
2. 打开仓库的「Actions」页面，选「构建 iOS 安装包」，点「Run workflow」。
3. 运行结束后，在「Releases」里下载 `MiaoYin-unsigned.ipa`。

这个 IPA 是**未签名**的，iPhone 不会直接接受，需要用自己的 Apple ID 重新签名：

- 用 Sideloadly 或 AltStore 导入 IPA，登录自己的 Apple ID 完成签名后安装；
- 免费 Apple ID 签名的应用 7 天后需要重新签名。

## 本机有 Mac 时

```bash
brew install xcodegen
xcodegen generate
open MiaoYin.xcodeproj
```

用 Xcode 选自己的开发者账号，直接运行到 iPhone 即可。

## 说明

- 变声完全在本机实时运算：变调走 `AVAudioUnitTimePitch`，音色走 `AVAudioUnitEQ`，混响/回声走 `AVAudioUnitReverb` 与 `AVAudioUnitDelay`。
- 不会上传任何声音到服务器，也不需要登录。
