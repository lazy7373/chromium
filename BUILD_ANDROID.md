# Building LAZYNOX Chromium for Android

This repository contains Chromium source. The source checkout is not the APK: compilation produces a much smaller installable package from the source, Android SDK/NDK tools, generated files, and native libraries.

## Build target

- Android ABI: ARM64
- GN output directory: `out/LAZYNOX`
- Android package ID: `com.cisco.wx2.android`
- Ninja target: `chrome_public_apk`

## Required build machine

Use a 64-bit x86-64 Linux machine. Chromium's Android build guide lists at least 8 GB RAM (16 GB or more recommended) and at least 100 GB free disk. For this repository's full checkout and build outputs, target 180 GB free disk to reduce the chance of running out of space.

A slow CPU can still build, but it may take many hours. The machine must remain available throughout checkout, dependency setup, hooks, and compilation. Windows and macOS are not supported for this Chromium Android build.

Official instructions: https://chromium.googlesource.com/chromium/src/+/main/docs/android_build_instructions.md

## Prepare the checkout

1. Clone or sync this repository on the Linux build machine using Chromium's `depot_tools` / `gclient` workflow.
2. Ensure the checkout is complete and synced, including Chromium DEPS dependencies.
3. Install `depot_tools` and make sure `gclient`, `gn`, and `autoninja` are on PATH.
4. From the Chromium source root, run:

```bash
./build/install-build-deps-android.sh --no-prompt
gclient runhooks
```

## Compile

From the Chromium source root:

```bash
export DEPOT_TOOLS=/path/to/depot_tools
bash scripts/build-android-apk.sh
```

Optional environment variables:

- `PACKAGE_ID`: defaults to `com.cisco.wx2.android`
- `OUT_DIR`: defaults to `out/LAZYNOX`
- `JOBS`: defaults to the number of available CPU cores

The script checks the operating system, available disk space, and checkout layout before starting the build. APK files are copied to `dist/` after a successful build.

## Signing and updating an existing installation

The build output is not automatically signed with the private key used by any previously installed app. Android only permits an in-place update when the signing certificate matches. Do not expect this APK to update an existing installation until the original signing key is available and configured securely. Never commit a keystore or signing password to this repository.

## Build order

Repository preparation is being committed first. Do not start the full Chromium compile until the build setup and runner capacity have been checked.
