#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Store notarytool credentials in macOS keychain.

Usage:
  scripts/setup_notary_profile.sh --profile <name> --apple-id <id> --team-id <id> --password <app-specific-password>

Example:
  scripts/setup_notary_profile.sh \
    --profile "houra-notary" \
    --apple-id "you@example.com" \
    --team-id "ABCDE12345" \
    --password "xxxx-xxxx-xxxx-xxxx"
EOF
}

PROFILE=""
APPLE_ID=""
TEAM_ID=""
PASSWORD=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile) PROFILE="${2:?missing value}"; shift 2 ;;
    --apple-id) APPLE_ID="${2:?missing value}"; shift 2 ;;
    --team-id) TEAM_ID="${2:?missing value}"; shift 2 ;;
    --password) PASSWORD="${2:?missing value}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage; exit 1 ;;
  esac
done

if [[ -z "$PROFILE" || -z "$APPLE_ID" || -z "$TEAM_ID" || -z "$PASSWORD" ]]; then
  usage
  exit 1
fi

xcrun notarytool store-credentials "$PROFILE" \
  --apple-id "$APPLE_ID" \
  --team-id "$TEAM_ID" \
  --password "$PASSWORD"

echo "Saved notary profile: $PROFILE"
