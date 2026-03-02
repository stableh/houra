#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Build and package Houra as a DMG.

Usage:
  scripts/release_dmg.sh [options]

Options:
  --project <path>          Xcode project path (default: houra.xcodeproj)
  --scheme <name>           Xcode scheme (default: houra)
  --configuration <name>    Build configuration (default: Release)
  --derived-data <path>     DerivedData output (default: build/derived-data)
  --dist-dir <path>         Distribution output folder (default: dist)
  --app-name <name>         App bundle display name (default: scheme value)
  --volume-name <name>      DMG volume name (default: app name)
  --output <path>           Output DMG path (default: <dist>/<app>-<config>.dmg)
  --sign-identity <name>    Developer ID Application identity
  --notarize                Submit DMG for notarization and staple it
  --notary-profile <name>   notarytool keychain profile name
  --apple-id <id>           Apple ID email (fallback when profile is not used)
  --apple-password <pass>   App-specific password (fallback when profile is not used)
  --team-id <id>            Apple Team ID (fallback when profile is not used)
  -h, --help                Show this help

Examples:
  scripts/release_dmg.sh

  scripts/release_dmg.sh \
    --sign-identity "Developer ID Application: Your Name (TEAMID)" \
    --notarize \
    --notary-profile "houra-notary"
EOF
}

PROJECT="houra.xcodeproj"
SCHEME="houra"
CONFIGURATION="Release"
DERIVED_DATA="build/derived-data"
DIST_DIR="dist"
APP_NAME=""
VOLUME_NAME=""
OUTPUT_DMG=""
SIGN_IDENTITY=""
DO_NOTARIZE=0
NOTARY_PROFILE=""
APPLE_ID=""
APPLE_PASSWORD=""
TEAM_ID=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project) PROJECT="${2:?missing value}"; shift 2 ;;
    --scheme) SCHEME="${2:?missing value}"; shift 2 ;;
    --configuration) CONFIGURATION="${2:?missing value}"; shift 2 ;;
    --derived-data) DERIVED_DATA="${2:?missing value}"; shift 2 ;;
    --dist-dir) DIST_DIR="${2:?missing value}"; shift 2 ;;
    --app-name) APP_NAME="${2:?missing value}"; shift 2 ;;
    --volume-name) VOLUME_NAME="${2:?missing value}"; shift 2 ;;
    --output) OUTPUT_DMG="${2:?missing value}"; shift 2 ;;
    --sign-identity) SIGN_IDENTITY="${2:?missing value}"; shift 2 ;;
    --notarize) DO_NOTARIZE=1; shift 1 ;;
    --notary-profile) NOTARY_PROFILE="${2:?missing value}"; shift 2 ;;
    --apple-id) APPLE_ID="${2:?missing value}"; shift 2 ;;
    --apple-password) APPLE_PASSWORD="${2:?missing value}"; shift 2 ;;
    --team-id) TEAM_ID="${2:?missing value}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$APP_NAME" ]]; then
  APP_NAME="$SCHEME"
fi

if [[ -z "$VOLUME_NAME" ]]; then
  VOLUME_NAME="$APP_NAME"
fi

mkdir -p "$DIST_DIR"
mkdir -p "$(dirname "$DERIVED_DATA")"

if [[ -z "$OUTPUT_DMG" ]]; then
  OUTPUT_DMG="${DIST_DIR}/${APP_NAME}-${CONFIGURATION}.dmg"
fi

echo "==> Building app (${SCHEME}, ${CONFIGURATION})"
ARCHIVE_PATH="${DERIVED_DATA}/${APP_NAME}.xcarchive"
rm -rf "$ARCHIVE_PATH"
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -archivePath "$ARCHIVE_PATH" \
  archive

APP_PATH="${ARCHIVE_PATH}/Products/Applications/${APP_NAME}.app"

if [[ ! -d "$APP_PATH" ]]; then
  CANDIDATE_APP="$(find "${ARCHIVE_PATH}/Products/Applications" -maxdepth 1 -type d -name '*.app' | head -n 1 || true)"
  if [[ -z "$CANDIDATE_APP" ]]; then
    echo "Could not find .app in ${ARCHIVE_PATH}/Products/Applications" >&2
    exit 1
  fi
  APP_PATH="$CANDIDATE_APP"
  APP_NAME="$(basename "$APP_PATH" .app)"
  if [[ -z "$VOLUME_NAME" ]]; then
    VOLUME_NAME="$APP_NAME"
  fi
  if [[ "$OUTPUT_DMG" == "${DIST_DIR}/${SCHEME}-${CONFIGURATION}.dmg" ]]; then
    OUTPUT_DMG="${DIST_DIR}/${APP_NAME}-${CONFIGURATION}.dmg"
  fi
fi

if [[ -n "$SIGN_IDENTITY" ]]; then
  echo "==> Re-signing app with Developer ID identity"
  codesign --force --deep --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP_PATH"
  codesign --verify --deep --strict --verbose=2 "$APP_PATH"
fi

STAGING_DIR="$(mktemp -d)"
cleanup() {
  rm -rf "$STAGING_DIR"
}
trap cleanup EXIT

cp -R "$APP_PATH" "$STAGING_DIR/"
ln -s /Applications "$STAGING_DIR/Applications"

echo "==> Creating DMG: ${OUTPUT_DMG}"
rm -f "$OUTPUT_DMG"
hdiutil create -volname "$VOLUME_NAME" -srcfolder "$STAGING_DIR" -ov -format UDZO "$OUTPUT_DMG"

if [[ -n "$SIGN_IDENTITY" ]]; then
  echo "==> Signing DMG"
  codesign --force --timestamp --sign "$SIGN_IDENTITY" "$OUTPUT_DMG"
  codesign --verify --verbose=2 "$OUTPUT_DMG"
fi

if [[ "$DO_NOTARIZE" -eq 1 ]]; then
  echo "==> Notarizing DMG"
  if [[ -n "$NOTARY_PROFILE" ]]; then
    xcrun notarytool submit "$OUTPUT_DMG" --keychain-profile "$NOTARY_PROFILE" --wait
  else
    if [[ -z "$APPLE_ID" || -z "$APPLE_PASSWORD" || -z "$TEAM_ID" ]]; then
      echo "Notarization requires --notary-profile OR (--apple-id, --apple-password, --team-id)." >&2
      exit 1
    fi
    xcrun notarytool submit "$OUTPUT_DMG" \
      --apple-id "$APPLE_ID" \
      --password "$APPLE_PASSWORD" \
      --team-id "$TEAM_ID" \
      --wait
  fi

  echo "==> Stapling ticket to DMG"
  xcrun stapler staple "$OUTPUT_DMG"
  xcrun stapler validate "$OUTPUT_DMG"
fi

echo "==> Done"
echo "DMG: $OUTPUT_DMG"
shasum -a 256 "$OUTPUT_DMG"
