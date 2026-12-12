#!/bin/sh
# Full local verification: both builds, the native C++ tests, then XCTest.
# Usage: scripts/verify.sh [simulator-udid]
set -eu
cd "$(dirname "$0")/.."

project=UltraWide.xcodeproj
scheme=UltraWide
log=$(mktemp "${TMPDIR:-/tmp}/ultrawide-verify.XXXXXX")
trap 'rm -f "$log"' EXIT

# Runs a command, keeps only actionable lines, and preserves its exit status.
run() {
  if "$@" >"$log" 2>&1; then
    status=0
  else
    status=1
  fi
  grep -E 'error:|warning:|BUILD|Failing tests|Executed [0-9]+ tests|\*\* TEST|^OK$|^FAILED' "$log" || true
  if [ "$status" -ne 0 ]; then
    echo "FAILED: $*" >&2
    exit 1
  fi
}

echo "== Building for iPhone (compiles the OpenCV engine) =="
run xcodebuild -project "$project" -scheme "$scheme" -configuration Debug \
  -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build

echo "== Building for the simulator =="
run xcodebuild -project "$project" -scheme "$scheme" -configuration Debug \
  -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build

echo "== Native C++ tests =="
for test in scripts/tests/test_*.py; do
  case "$test" in
    *native_blend_plan.py|*stitch_projection.py)
      echo "-- $(basename "$test") needs opencv-python-headless 4.13, skipped"
      continue ;;
  esac
  echo "-- $(basename "$test")"
  run python3 "$test"
done

echo "== XCTest =="
udid=${1:-}
if [ -z "$udid" ]; then
  udid=$(xcrun simctl list devices available --json | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
for runtime in sorted(devices, reverse=True):
    for device in devices[runtime]:
        if device["name"].startswith("iPhone"):
            print(device["udid"])
            raise SystemExit
')
fi
run xcodebuild test -project "$project" -scheme "$scheme" \
  -destination "id=$udid" CODE_SIGNING_ALLOWED=NO

echo "Verification finished."
