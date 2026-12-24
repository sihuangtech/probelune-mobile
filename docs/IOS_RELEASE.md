# Build and upload the iOS app

[简体中文](IOS_RELEASE.zh-CN.md)

`tool/release_ios.sh` builds a signed IPA with Flutter, validates it and uploads it to App Store Connect. It does not submit the app for review; you do that in App Store Connect.

## One-time setup

You need a Mac with Xcode 26 or later, Flutter, and an Apple Developer Program membership.

1. **App record.** App Store Connect must already have an app with the bundle ID `cn.skstudio.probe.ios`. To publish a fork, change the bundle ID in the Xcode project and in the script.
2. **Signing.** In Xcode, open Settings > Accounts and add your Apple Account. Xcode then creates the certificates and profiles during the build. The App ID needs the Push Notifications capability.
3. **API key.** In App Store Connect, open Users and Access > Integrations > App Store Connect API > Team Keys and generate a key with the App Manager role. Only an Admin or the Account Holder can do this. Note the key ID and the issuer ID.
4. **Key file.** Download `AuthKey_<key ID>.p8`. Apple lets you download it only once. Store it outside the repository:

   ```sh
   mkdir -p ~/.appstoreconnect/private_keys
   mv ~/Downloads/AuthKey_*.p8 ~/.appstoreconnect/private_keys/
   chmod 600 ~/.appstoreconnect/private_keys/*.p8
   ```

5. **Local settings.** Copy the template and fill it in. Git ignores the copy.

   ```sh
   cp ios/appstore.env.example ios/appstore.env
   ```

   | Setting | Where to find it |
   | --- | --- |
   | `APP_STORE_TEAM_ID` | developer.apple.com > Account > Membership details |
   | `APP_STORE_API_KEY_ID` | The key's row on the Team Keys page |
   | `APP_STORE_API_ISSUER_ID` | Above the list on the Team Keys page |
   | `APP_STORE_API_KEY_DIR` | Optional; only if the `.p8` file is in another folder |

6. **Push (optional).** Put `firebase-config.json` in the repository root, using the **iOS** `FIREBASE_APP_ID`. Without this file the app is built with push disabled. See [push setup](RELEASE.md#optional-firebase).

## Release

1. Set the version in `pubspec.yaml`, for example `version: 0.2.0+2`. The part after `+` is the build number. Every upload needs a new one, even if the previous build was never submitted.
2. Update the changelogs and commit.
3. Run the script:

   ```sh
   tool/release_ios.sh
   ```

The script runs `flutter analyze` and `flutter test`, builds the IPA, checks its bundle ID and version, validates it with Apple, and asks before uploading.

| Command | Effect |
| --- | --- |
| `tool/release_ios.sh` | Build, validate, ask, upload |
| `tool/release_ios.sh --no-upload` | Build and validate only |
| `tool/release_ios.sh --upload-only` | Upload the IPA from the last build |
| `tool/release_ios.sh --build-number 3` | Use another build number without editing `pubspec.yaml` |
| `tool/release_ios.sh --yes` | Upload without asking |

If you built with `--build-number`, pass the same number to `--upload-only`.

The IPA is in `build/ios/ipa/` and the Xcode archive is in `build/ios/archive/`. `flutter clean` deletes both.

## After the upload

1. Wait for Apple's email saying that processing has finished.
2. Test the build with TestFlight on a real device.
3. In App Store Connect, create the matching version, select the build, and fill in the text and screenshots from [the submission details](app-store/APP_STORE_CONNECT.en-US.md).
4. Choose Add for Review, then submit.

## Troubleshooting

| Message | What to do |
| --- | --- |
| `API key not found` | Check that the file name is `AuthKey_<key ID>.p8` and that the key ID matches |
| `No Accounts` or `No profiles for 'cn.skstudio.probe.ios'` | Add your Apple Account in Xcode and check the team ID |
| `expected one IPA ... found 0` | The export failed. The reason is in the Flutter output above; it is usually signing |
| Build number already used | Increase the number after `+` in `pubspec.yaml` and build again |
| Authentication failed (401) | Check the key ID and issuer ID, and that the key has not been revoked |
| An agreement is missing or has expired | The Account Holder must accept it in App Store Connect |

Never commit the `.p8` file or `ios/appstore.env`. If a key leaks, revoke it in App Store Connect at once.

## References

- [Apple: Upload builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)
- [Apple: Creating API keys](https://developer.apple.com/documentation/appstoreconnectapi/creating-api-keys-for-app-store-connect-api)
- [Apple: Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/)
- [Flutter: Build and release an iOS app](https://docs.flutter.dev/deployment/ios)
