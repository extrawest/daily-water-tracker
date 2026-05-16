#!/usr/bin/env bash
# Upload iOS dSYM bundles from `flutter build ipa` to Firebase Crashlytics.
# Usage: upload_crashlytics_dsyms.sh <path/to/GoogleService-Info.plist>
set -euo pipefail

GSP="${1:?Usage: upload_crashlytics_dsyms.sh <GoogleService-Info.plist>}"
ROOT="${CM_BUILD_DIR:-$PWD}"
ARCHIVE_DSYMS="${ROOT}/build/ios/archive/Runner.xcarchive/dSYMs"

if [[ ! -f "$GSP" ]]; then
  echo "GoogleService-Info.plist not found: $GSP" >&2
  exit 1
fi

UPLOAD_SYMBOLS="$(find "${ROOT}/ios/Pods" -path '*/FirebaseCrashlytics/upload-symbols' -type f 2>/dev/null | head -1)"
if [[ -z "$UPLOAD_SYMBOLS" ]]; then
  echo "FirebaseCrashlytics upload-symbols not found under ios/Pods. Run pod install first." >&2
  exit 1
fi

if [[ ! -d "$ARCHIVE_DSYMS" ]]; then
  echo "No dSYM directory at ${ARCHIVE_DSYMS} — skipping Crashlytics symbol upload."
  exit 0
fi

shopt -s nullglob
dsyms=( "${ARCHIVE_DSYMS}"/*.dSYM )
if [[ ${#dsyms[@]} -eq 0 ]]; then
  echo "No .dSYM bundles in ${ARCHIVE_DSYMS} — skipping Crashlytics symbol upload."
  exit 0
fi

echo "Uploading ${#dsyms[@]} dSYM bundle(s) to Firebase Crashlytics (GSP: ${GSP})"
for dsym in "${dsyms[@]}"; do
  echo "  → $(basename "$dsym")"
  "$UPLOAD_SYMBOLS" -gsp "$GSP" -p ios "$dsym"
done
echo "Crashlytics dSYM upload finished."
