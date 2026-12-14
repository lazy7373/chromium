#!/usr/bin/env bash
set -euo pipefail

# Build the LAZYNOX ARM64 Android APK from this Chromium checkout.
# Run on 64-bit Linux. Official Chromium guidance: >=100 GB free disk,
# >=8 GB RAM (16 GB+ recommended); 180 GB free disk is a safer target.

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${OUT_DIR:-out/LAZYNOX}"
PACKAGE_ID="${PACKAGE_ID:-com.cisco.wx2.android}"
JOBS="${JOBS:-$(nproc)}"

if [[ "$(uname -s)" != "Linux" || "$(uname -m)" != "x86_64" ]]; then
  echo "ERROR: Chromium Android builds require x86-64 Linux." >&2
  exit 1
fi

FREE_GB="$(df -BG "$ROOT" | awk 'NR==2 {gsub("G","",$4); print $4}')"
if (( FREE_GB < 100 )); then
  echo "ERROR: Need at least 100 GB free disk; found ${FREE_GB} GB." >&2
  exit 1
fi
if (( FREE_GB < 180 )); then
  echo "WARNING: Less than 180 GB free. The build may run out of disk." >&2
fi

if [[ -z "${DEPOT_TOOLS:-}" || ! -x "${DEPOT_TOOLS}/gclient" ]]; then
  echo "ERROR: Set DEPOT_TOOLS to the path containing gclient." >&2
  exit 1
fi
export PATH="${DEPOT_TOOLS}:$PATH"

cd "$ROOT"
if [[ ! -f DEPS || ! -d chrome/android ]]; then
  echo "ERROR: Run this script from the root of a synced Chromium source checkout." >&2
  exit 1
fi

./build/install-build-deps-android.sh --no-prompt
gclient runhooks

gn gen "$OUT_DIR" --args="target_os=\"android\" target_cpu=\"arm64\" is_debug=false is_official_build=false chrome_public_manifest_package=\"$PACKAGE_ID\""
autoninja -C "$OUT_DIR" -j"$JOBS" chrome_public_apk

mkdir -p "$ROOT/dist"
find "$OUT_DIR/apks" -maxdepth 1 -type f -name '*.apk' -exec cp -v {} "$ROOT/dist/" \;
shopt -s nullglob
APKS=("$ROOT"/dist/*.apk)
if (( ${#APKS[@]} == 0 )); then
  echo "ERROR: Build finished but no APK was found in $OUT_DIR/apks." >&2
  exit 1
fi
printf '\nBuild output:\n'
printf '%s\n' "${APKS[@]}"
