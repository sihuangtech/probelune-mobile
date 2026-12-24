# Changelog

[简体中文](CHANGELOG.zh-CN.md)

Notable changes, grouped by version. Dates are release dates (UTC+8). Downloads and validation notes are on [GitHub Releases](https://github.com/sihuangtech/probelune-mobile/releases).

## [0.2.0] - 2026-12-25

### Added

- Tide panel on the overview: the water level shows the share of healthy monitors, and failing monitors are listed on it.
- "Log in again" action when a saved session has expired, with the dashboard URL and username filled in.
- Script and guide for building the iOS app and uploading it to App Store Connect.

### Changed

- Overview servers and targets are grouped into lists, with one dot per probe location.
- Monitor filters take less space: protocol types scroll in one row and the status filter is a menu.
- Redesigned dark theme, clearer status colors, and a new look for the welcome and connect screens.
- Dependencies updated, including Firebase Core 5.3.0, Firebase Messaging 17.2.0 and Mobile Scanner 7.5.1.
- Android build tools updated to Gradle 9.5.0, Android Gradle Plugin 9.3.1 and Kotlin 2.4.20.
- Interface code moved to the `material_ui` package, because Flutter deprecated its built-in Material library.

### Fixed

- Retry kept failing after a session expired because it reused the expired session.
- Logging in to a saved dashboard again keeps its position in the list and its push registration.

## [0.1.1] - 2026-11-03

The v0.1.1 source snapshot was refreshed on 2026-11-04.

### Added

- Native management of monitors, nodes, notification channels, maintenance windows, members, sessions and devices, according to server permissions.
- Availability cells with configurable lookback and cell duration, and latency in monitor lists.
- Protocol and status filters for monitors, and evidence sharing.
- Diagnostic results grouped by run and node.
- Interface in English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French and Spanish.
- Light, dark and system themes. Language and theme choices are remembered.
- About page with version details, licenses and the source link.
- iOS export-compliance declaration, and iPhone and iPad App Store screenshots in English and Simplified Chinese.

### Changed

- Application identifiers are now `cn.skstudio.probe.android` and `cn.skstudio.probe.ios`. Devices treat this as a different app from 0.1.0 builds.
- New Probelune launcher icon and consistent product name.
- Settings are grouped by task, with roomier navigation, monitor and history controls.
- The selected dashboard is remembered across app restarts.

### Fixed

- Low contrast in history and pairing screens.

## [0.1.0] - 2026-11-03

### Added

- Flutter client for Android and iOS with multiple dashboards and one-time pairing.
- Monitor history and evidence, node health, incident response and in-app rechecks with cancellation.
- Secure session and cache storage with an explicit offline state.
- English and Simplified Chinese interface, and optional self-managed FCM push.
- Release signing, privacy and push provider documentation.

[0.2.0]: https://github.com/sihuangtech/probelune-mobile/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/sihuangtech/probelune-mobile/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/sihuangtech/probelune-mobile/releases/tag/v0.1.0
