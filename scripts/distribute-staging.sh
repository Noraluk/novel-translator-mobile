#!/usr/bin/env bash
set -euo pipefail

APP_ID="1:540080619544:android:5d7f35c974aaa84189c36d"
GROUPS="${FIREBASE_APP_DISTRIBUTION_GROUPS:-testers}"
BUILD_MODE="${FIREBASE_APP_DISTRIBUTION_BUILD_MODE:-debug}"

case "$BUILD_MODE" in
  debug)
    APK_PATH="build/app/outputs/flutter-apk/app-debug.apk"
    ;;
  release)
    APK_PATH="build/app/outputs/flutter-apk/app-release.apk"
    ;;
  *)
    echo "Unsupported FIREBASE_APP_DISTRIBUTION_BUILD_MODE: $BUILD_MODE"
    echo "Use: debug or release"
    exit 1
    ;;
esac

if ! command -v firebase >/dev/null 2>&1; then
  echo "Firebase CLI is not installed. Install it, then run: firebase login"
  exit 1
fi

if ! firebase projects:list >/dev/null 2>&1; then
  echo "Firebase CLI is not logged in. Run: firebase login"
  exit 1
fi

release_notes="${1:-}"
if [[ -z "$release_notes" ]]; then
  short_sha="$(git rev-parse --short HEAD 2>/dev/null || true)"
  commit_subject="$(git log -1 --pretty=%s 2>/dev/null || true)"
  release_notes="Staging build"

  if [[ -n "$short_sha" || -n "$commit_subject" ]]; then
    release_notes="Staging build ${short_sha}"
    if [[ -n "$commit_subject" ]]; then
      release_notes="${release_notes}: ${commit_subject}"
    fi
  fi
fi

flutter pub get
flutter build apk "--$BUILD_MODE" --dart-define-from-file=config/app-config.staging.json

firebase appdistribution:distribute "$APK_PATH" \
  --app "$APP_ID" \
  --groups "$GROUPS" \
  --release-notes "$release_notes"

echo "Uploaded $APK_PATH to Firebase App Distribution groups: $GROUPS"
