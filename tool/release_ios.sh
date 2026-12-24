#!/bin/bash
# Builds a signed iOS release with Flutter and uploads it to App Store Connect.
# It never submits the app for review. Setup: docs/IOS_RELEASE.md
set -euo pipefail
cd "$(dirname "$0")/.."

BUNDLE_ID=cn.skstudio.probe.ios
CONFIG=ios/appstore.env
IPA_DIR=build/ios/ipa

usage() {
  cat <<'USAGE'
Usage: tool/release_ios.sh [options]

  (no options)        check, build, validate, ask, then upload
  --no-upload         check, build and validate, but do not upload
  --upload-only       validate and upload the IPA from the last build
  --build-number N    use N instead of the build number in pubspec.yaml
  --yes               upload without asking for confirmation
  -h, --help          show this help
USAGE
}
die() { echo "error: $*" >&2; exit 1; }
step() { printf '\n==> %s\n' "$*"; }

upload=1 build=1 confirm=1 build_number=''
while [ $# -gt 0 ]; do
  case "$1" in
    --no-upload) upload=0 ;;
    --upload-only) build=0 ;;
    --build-number) [ $# -ge 2 ] || die '--build-number needs a value'; build_number=$2; shift ;;
    --yes) confirm=0 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown option: $1" ;;
  esac
  shift
done
[ "$upload$build" != 00 ] || die '--no-upload and --upload-only cannot be combined'

# --- Requirements -----------------------------------------------------------
[ "$(uname)" = Darwin ] || die 'iOS releases can only be built on macOS'
command -v flutter >/dev/null || die 'flutter is not on PATH'
xcode=$(xcodebuild -version 2>/dev/null | awk 'NR==1 {print $2}')
[ -n "$xcode" ] || die 'Xcode is not installed or not selected (see xcode-select)'
# App Store Connect rejects uploads built with anything older since 2026-04-28.
[ "${xcode%%.*}" -ge 26 ] || die "Xcode 26 or later is required, found $xcode"

if [ -f "$CONFIG" ]; then
  set -a; . "./$CONFIG"; set +a
fi
for name in APP_STORE_TEAM_ID APP_STORE_API_KEY_ID APP_STORE_API_ISSUER_ID; do
  [ -n "${!name:-}" ] || die "$name is not set. Copy $CONFIG.example to $CONFIG and fill it in"
done
key_dir=${APP_STORE_API_KEY_DIR:-$HOME/.appstoreconnect/private_keys}
[ -f "$key_dir/AuthKey_$APP_STORE_API_KEY_ID.p8" ] ||
  die "API key not found: $key_dir/AuthKey_$APP_STORE_API_KEY_ID.p8"

pubspec=$(sed -n 's/^version:[[:space:]]*\([^[:space:]]*\).*/\1/p' pubspec.yaml)
version=${pubspec%%+*}
if [ -z "$build_number" ]; then
  case "$pubspec" in *+*) build_number=${pubspec#*+} ;; esac
fi
[[ "$version" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]] || die "unsupported version in pubspec.yaml: $pubspec"
[[ "$build_number" =~ ^[0-9]+(\.[0-9]+){0,2}$ ]] || die "invalid build number: '$build_number'"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# --- Build ------------------------------------------------------------------
if [ "$build" = 1 ]; then
  if [ -n "$(git status --porcelain --untracked-files=no 2>/dev/null)" ]; then
    echo 'warning: there are uncommitted changes, so this build matches no commit' >&2
  fi
  args=(--release --build-name "$version" --build-number "$build_number")
  if [ -f firebase-config.json ]; then
    if grep -q ':android:' firebase-config.json; then
      die 'firebase-config.json holds the Android FIREBASE_APP_ID; use the iOS one'
    fi
    args+=(--dart-define-from-file=firebase-config.json)
    push=enabled
  else
    push='disabled (no firebase-config.json)'
  fi

  step "Checking Probelune $version ($build_number), push $push"
  flutter pub get
  flutter analyze
  flutter test

  cat > "$work/ExportOptions.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>export</string>
  <key>signingStyle</key><string>automatic</string>
  <key>teamID</key><string>$APP_STORE_TEAM_ID</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST
  plutil -lint -s "$work/ExportOptions.plist"

  step 'Building the signed IPA'
  # flutter build ipa exits with 0 even when the export fails, so remove old
  # packages first and require a new one afterwards.
  rm -f "$IPA_DIR"/*.ipa
  # Flutter passes FLUTTER_XCODE_* on to xcodebuild, so the team ID does not
  # have to be written into the Xcode project.
  FLUTTER_XCODE_DEVELOPMENT_TEAM=$APP_STORE_TEAM_ID \
    flutter build ipa "${args[@]}" --export-options-plist="$work/ExportOptions.plist"
fi

# --- Verify -----------------------------------------------------------------
shopt -s nullglob
packages=("$IPA_DIR"/*.ipa)
[ "${#packages[@]}" -eq 1 ] || die "expected one IPA in $IPA_DIR, found ${#packages[@]}"
ipa=${packages[0]}

unzip -p "$ipa" 'Payload/*.app/Info.plist' > "$work/Info.plist" || die "cannot read $ipa"
info() { plutil -extract "$1" raw -o - "$work/Info.plist"; }
actual="$(info CFBundleIdentifier) $(info CFBundleShortVersionString) $(info CFBundleVersion)"
[ "$actual" = "$BUNDLE_ID $version $build_number" ] ||
  die "the IPA contains '$actual', expected '$BUNDLE_ID $version $build_number'"

# altool looks for AuthKey_<id>.p8 in this directory.
export API_PRIVATE_KEYS_DIR=$key_dir
auth=(--api-key "$APP_STORE_API_KEY_ID" --api-issuer "$APP_STORE_API_ISSUER_ID")

step "Validating $ipa with App Store Connect"
xcrun altool --validate-app "$ipa" "${auth[@]}"

if [ "$upload" = 0 ]; then
  step "Validated, not uploaded. Upload it with: tool/release_ios.sh --upload-only"
  exit 0
fi

# --- Upload -----------------------------------------------------------------
if [ "$confirm" = 1 ]; then
  [ -t 0 ] || die 'not running in a terminal; pass --yes to upload without asking'
  echo
  read -r -p "Upload $version ($build_number) to App Store Connect? A build number cannot be reused. [y/N] " answer
  case "$answer" in y|Y|yes|YES) ;; *) echo 'Not uploaded.'; exit 0 ;; esac
fi
step "Uploading $version ($build_number)"
xcrun altool --upload-package "$ipa" "${auth[@]}" --show-progress

step 'Uploaded'
echo 'Apple emails you when processing finishes. Then choose the build in'
echo 'App Store Connect and submit it for review: https://appstoreconnect.apple.com/apps'
