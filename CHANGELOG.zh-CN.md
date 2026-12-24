# 更新日志

[English](CHANGELOG.md)

按版本记录主要改动。日期为发布日期（UTC+8）。下载文件和验证说明见 [GitHub Releases](https://github.com/sihuangtech/probelune-mobile/releases)。

## [0.2.0] - 2026-12-25

### 新增

- 总览新增潮位图：水位表示正常监测的占比，异常监测直接列在上面。
- 已保存的登录过期后显示“重新登录”，并自动填好面板地址和用户名。
- 构建 iOS 应用并上传到 App Store Connect 的脚本和说明文档。

### 变更

- 总览的服务器和监测目标合并成列表，每个圆点代表一个探测位置。
- 监测筛选更紧凑：检测类型改为单行滑动，状态筛选改为菜单。
- 重新设计深色主题，状态颜色更清晰，并更新欢迎页和连接页。
- 更新依赖，包括 Firebase Core 5.3.0、Firebase Messaging 17.2.0 和 Mobile Scanner 7.5.1。
- 更新 Android 构建工具：Gradle 9.5.0、Android Gradle Plugin 9.3.1 和 Kotlin 2.4.20。
- 界面代码改用 `material_ui` 包，因为 Flutter 已弃用内置的 Material 库。

### 修复

- 登录过期后点“重试”仍使用过期会话，因此一直失败的问题。
- 重新登录已保存的面板时，保留它在列表中的位置和推送注册。

## [0.1.1] - 2026-11-03

v0.1.1 的源码快照于 2026-11-04 更新过。

### 新增

- 按服务器权限在手机上管理监测、节点、通知渠道、维护窗口、成员、会话和设备。
- 可用性色块，可设置回看范围和色块时长；监测列表显示延迟。
- 按协议和状态筛选监测，分享诊断证据。
- 诊断结果按同一次执行和节点分组。
- 界面支持英语、简体中文、繁体中文、日语、韩语、德语、法语和西班牙语。
- 浅色、深色和跟随系统主题，并记住语言和主题选择。
- 关于页面，包含版本信息、许可证和源码链接。
- iOS 加密出口合规声明，以及中英文 iPhone 和 iPad App Store 截图。

### 变更

- 应用标识改为 `cn.skstudio.probe.android` 和 `cn.skstudio.probe.ios`。设备会把它视为与 0.1.0 不同的应用。
- 新的 Probelune 启动图标，并统一产品名称。
- 设置按任务分组，导航、监测和历史操作区更宽松。
- 重启应用后保留上次选择的面板。

### 修复

- 历史和配对页面对比度过低的问题。

## [0.1.0] - 2026-11-03

### 新增

- Android 和 iOS 的 Flutter 客户端，支持多个面板和一次性配对。
- 监测历史与证据、节点健康状态、故障处理，以及可取消的应用内复查。
- 安全存储会话和缓存，并明确显示离线状态。
- 中英文界面，以及可选的自管 FCM 推送。
- 发布签名、隐私和推送服务配置文档。

[0.2.0]: https://github.com/sihuangtech/probelune-mobile/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/sihuangtech/probelune-mobile/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/sihuangtech/probelune-mobile/releases/tag/v0.1.0
