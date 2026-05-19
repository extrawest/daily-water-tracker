#!/usr/bin/env bash
# Upload iOS dSYM bundles from `flutter build ipa` to Firebase Crashlytics.
# Usage: upload_crashlytics_dsyms.sh <path/to/GoogleService-Info.plist>
set -euo pipefail

GSP="${1:?Usage: upload_crashlytics_dsyms.sh <GoogleService-Info.plist>}"
ROOT="${CM_BUILD_DIR:-$PWD}"
ARCHIVE_DSYMS="${ROOT}/build/ios/archive/Runner.xcarchive/dSYMs"

# Symbols required for readable Flutter/Crashlytics stack traces.
REQUIRED_DSYM_NAMES=(
  "Runner.app.dSYM"
  "App.framework.dSYM"
  "Flutter.framework.dSYM"
)

if [[ ! -f "$GSP" ]]; then
  echo "GoogleService-Info.plist not found: $GSP" >&2
  exit 1
fi

find_upload_symbols() {
  find "${ROOT}/ios/Pods" "${ROOT}/ios/.symlinks" \
    -path '*/FirebaseCrashlytics/upload-symbols' -type f 2>/dev/null | head -1
}

UPLOAD_SYMBOLS="$(find_upload_symbols)"
if [[ -z "$UPLOAD_SYMBOLS" ]]; then
  echo "FirebaseCrashlytics upload-symbols not found (Pods/SPM). Run pod install before build." >&2
  exit 1
fi

if [[ ! -d "$ARCHIVE_DSYMS" ]]; then
  echo "No dSYM directory at ${ARCHIVE_DSYMS} — skipping Crashlytics symbol upload."
  exit 0
fi

upload_one_dsym() {
  local dsym_path="$1"
  local required="${2:-false}"
  local name
  name="$(basename "$dsym_path")"

  echo "  → ${name}"
  if "$UPLOAD_SYMBOLS" -gsp "$GSP" -p ios "$dsym_path"; then
    echo "    ✓ uploaded"
    return 0
  fi

  echo "    ✗ upload failed" >&2
  if [[ "$required" == "true" ]]; then
    return 1
  fi
  echo "    (optional dSYM — continuing)"
  return 0
}

shopt -s nullglob
all_dsyms=( "${ARCHIVE_DSYMS}"/*.dSYM )
if [[ ${#all_dsyms[@]} -eq 0 ]]; then
  echo "No .dSYM bundles in ${ARCHIVE_DSYMS} — skipping Crashlytics symbol upload."
  exit 0
fi

echo "Uploading dSYM bundle(s) to Firebase Crashlytics (GSP: ${GSP})"

required_failed=0
for required_name in "${REQUIRED_DSYM_NAMES[@]}"; do
  required_path="${ARCHIVE_DSYMS}/${required_name}"
  if [[ -d "$required_path" ]]; then
    upload_one_dsym "$required_path" true || required_failed=1
  else
    echo "  ! missing required dSYM: ${required_name}" >&2
    required_failed=1
  fi
done

for dsym in "${all_dsyms[@]}"; do
  name="$(basename "$dsym")"
  for required_name in "${REQUIRED_DSYM_NAMES[@]}"; do
    if [[ "$name" == "$required_name" ]]; then
      continue 2
    fi
  done
  upload_one_dsym "$dsym" false || true
done

if [[ "$required_failed" -ne 0 ]]; then
  echo "Crashlytics dSYM upload failed for one or more required app symbols." >&2
  exit 1
fi

echo "Crashlytics dSYM upload finished."
