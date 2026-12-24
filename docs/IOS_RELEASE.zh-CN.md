# 构建并上传 iOS 应用

[English](IOS_RELEASE.md)

`tool/release_ios.sh` 用 Flutter 构建已签名的 IPA，验证后上传到 App Store Connect。它不会提交审核，提交审核需要你在 App Store Connect 里操作。

## 首次设置

需要一台装有 Xcode 26 或更高版本和 Flutter 的 Mac，以及 Apple Developer Program 会员资格。

1. **应用记录**：App Store Connect 里要已有 Bundle ID 为 `cn.skstudio.probe.ios` 的应用。如果发布的是分叉版本，需要同时修改 Xcode 项目和脚本里的 Bundle ID。
2. **签名**：在 Xcode 的 Settings > Accounts 里登录 Apple 账户，构建时 Xcode 会自动创建证书和描述文件。App ID 需要开启 Push Notifications 能力。
3. **API 密钥**：在 App Store Connect 打开“用户和访问 > 集成 > App Store Connect API > 团队密钥”，生成一个“App 管理”角色的密钥。只有管理员或账户持有人可以生成。记下密钥 ID 和 Issuer ID。
4. **密钥文件**：下载 `AuthKey_<密钥 ID>.p8`。苹果只允许下载一次。把它放在仓库以外：

   ```sh
   mkdir -p ~/.appstoreconnect/private_keys
   mv ~/Downloads/AuthKey_*.p8 ~/.appstoreconnect/private_keys/
   chmod 600 ~/.appstoreconnect/private_keys/*.p8
   ```

5. **本地配置**：复制模板并填写。复制出来的文件已被 Git 忽略。

   ```sh
   cp ios/appstore.env.example ios/appstore.env
   ```

   | 配置项 | 在哪里找 |
   | --- | --- |
   | `APP_STORE_TEAM_ID` | developer.apple.com > Account > Membership details |
   | `APP_STORE_API_KEY_ID` | 团队密钥页面中该密钥所在的行 |
   | `APP_STORE_API_ISSUER_ID` | 团队密钥页面的列表上方 |
   | `APP_STORE_API_KEY_DIR` | 可选，仅当 `.p8` 文件放在其他文件夹时填写 |

6. **推送（可选）**：把 `firebase-config.json` 放在仓库根目录，其中 `FIREBASE_APP_ID` 要用 **iOS** 的。没有这个文件时，构建出的应用不带推送功能。见[推送设置](RELEASE.md#optional-firebase)。

## 发布

1. 在 `pubspec.yaml` 里设置版本，例如 `version: 0.2.0+2`。`+` 后面是构建号，每次上传都要用新的，即使上一个包没有提交审核。
2. 更新中英文更新日志并提交代码。
3. 运行脚本：

   ```sh
   tool/release_ios.sh
   ```

脚本会依次运行 `flutter analyze` 和 `flutter test`、构建 IPA、核对 Bundle ID 和版本、交给苹果验证，上传前会再问你一次。

| 命令 | 作用 |
| --- | --- |
| `tool/release_ios.sh` | 构建、验证、询问、上传 |
| `tool/release_ios.sh --no-upload` | 只构建和验证 |
| `tool/release_ios.sh --upload-only` | 上传上次构建的 IPA |
| `tool/release_ios.sh --build-number 3` | 使用其他构建号，不修改 `pubspec.yaml` |
| `tool/release_ios.sh --yes` | 不询问，直接上传 |

如果构建时用了 `--build-number`，`--upload-only` 也要带上同一个构建号。

IPA 在 `build/ios/ipa/`，Xcode 归档在 `build/ios/archive/`。`flutter clean` 会把两者都删掉。

## 上传之后

1. 等待苹果发来处理完成的邮件。
2. 通过 TestFlight 在真机上测试。
3. 在 App Store Connect 创建对应版本，选择这个构建，并按[提交资料](app-store/APP_STORE_CONNECT.zh-CN.md)填写文案和截图。
4. 点击“添加以供审核”，然后提交。

## 常见问题

| 提示 | 处理方法 |
| --- | --- |
| `API key not found` | 检查文件名是否为 `AuthKey_<密钥 ID>.p8`，以及密钥 ID 是否一致 |
| `No Accounts` 或 `No profiles for 'cn.skstudio.probe.ios'` | 在 Xcode 里登录 Apple 账户，并检查团队 ID |
| `expected one IPA ... found 0` | 导出失败，原因在上方的 Flutter 输出里，通常是签名问题 |
| 构建号已被使用 | 把 `pubspec.yaml` 中 `+` 后面的数字加大，重新构建 |
| 身份验证失败（401） | 检查密钥 ID 和 Issuer ID，并确认密钥没有被撤销 |
| 协议缺失或已过期 | 由账户持有人在 App Store Connect 里接受协议 |

不要提交 `.p8` 文件和 `ios/appstore.env`。密钥一旦泄露，立即在 App Store Connect 里撤销。

## 参考资料

- [Apple：上传构建版本](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)
- [Apple：创建 API 密钥](https://developer.apple.com/documentation/appstoreconnectapi/creating-api-keys-for-app-store-connect-api)
- [Apple：即将实施的要求](https://developer.apple.com/support/upcoming-requirements/)
- [Flutter：构建并发布 iOS 应用](https://docs.flutter.dev/deployment/ios)
