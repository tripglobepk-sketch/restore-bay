# Build and release guide

## Requirements

| Tool | Version used |
| --- | --- |
| Godot | 4.8 stable (standard build, GL Compatibility renderer) |
| Export templates | Godot 4.8 stable |
| Java | JDK 17 (Temurin) |
| Android SDK | platform-tools, platforms;android-36, build-tools;36.1.0, cmdline-tools;latest |
| Python 3 | optional, only to regenerate art and audio (`tools/`) |

Godot 4.8 validates the Android preset against the SDK, so the SDK folder must
contain `platform-tools`, `build-tools/36.1.0`, `platforms/android-36` and
`cmdline-tools/latest`.

## Vehicle import (required before opening the project)

Run `python3 -m pip install Pillow==11.3.0` then `python3 tools/fleet.py` from the root. The source plates under docs/plates are cropped and keyed into assets/studio. Run again after changing any plate. Actions performs this step automatically. Use an isolated Godot user directory for tests; the test runner resets progress.

## Godot editor settings

The Android SDK, the JDK and the debug keystore are read from the editor
settings file (`editor_settings-4.x.tres` in the Godot config folder):

```
export/android/android_sdk_path = "/path/to/android-sdk"
export/android/java_sdk_path = "/path/to/jdk-17"
export/android/debug_keystore = "/path/to/.android/debug.keystore"
export/android/debug_keystore_user = "androiddebugkey"
export/android/debug_keystore_pass = "android"
```

Create the debug keystore once:

```bash
mkdir -p ~/.android
keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android \
  -keystore ~/.android/debug.keystore -storepass android \
  -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deststoretype pkcs12
```

## Run the game on a desktop

```bash
godot --path .                     # play
godot --editor --path .            # open the editor
```

## Automated checks

```bash
godot --headless --path . --import
godot --headless --path . res://tests/test_runner.tscn
```

The runner prints `=== n checks, m failures ===` and exits non-zero on failure.
It loads every art, audio and icon asset, opens the menu and garage, upgrades a
tool, claims the daily bonus, reloads the profile and plays all six jobs from
start to results through a test hook (`debug_finish_all`).

Syntax only:

```bash
for f in autoload/*.gd scripts/*.gd scripts/screens/*.gd; do
  godot --headless --path . --check-only --script "$f"
done
```

## Android APK

```bash
export JAVA_HOME=/path/to/jdk-17
export ANDROID_HOME=/path/to/android-sdk
mkdir -p build/android
godot --headless --path . --export-debug "Android" build/android/restore-bay-debug.apk
```

Check the result:

```bash
$ANDROID_HOME/build-tools/36.1.0/aapt2 dump badging build/android/restore-bay-debug.apk
$ANDROID_HOME/build-tools/36.1.0/apksigner verify --print-certs build/android/restore-bay-debug.apk
```

The preset (`export_presets.cfg`) builds `arm64-v8a` and `x86_64`, package
`com.restorebay.game`, min SDK 24 (Android 7.0), target SDK 36, portrait,
immersive mode, vibration permission.

### Signed release build

1. Create a keystore for the store:

   ```bash
   keytool -genkeypair -v -keystore release.keystore -alias restorebay \
     -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Add the release keys to the Godot editor settings
   (`export/android/release_keystore`, `..._user`, `..._pass`), or set the same
   fields in the Android preset.
3. Bump `version/code` and `version/name` in `export_presets.cfg`.
4. Export:

   ```bash
   godot --headless --path . --export-release "Android" build/android/restore-bay.apk
   ```

Never commit a keystore or its passwords.

## Web build (used for play testing)

```bash
godot --headless --path . --export-release "Web" build/web/index.html
cd build/web && python3 -m http.server 3000
```

### QA deep links

The web and desktop builds accept a debug link, used for screenshots and manual
QA. Desktop: `godot --path . -- --link="?level=0&stage=3"`.

```
?level=0&stage=3          open job 1 (0-based) at stage 4 (foam)
?level=2&stage=6          job 3, repair stage
?level=0&stage=4&prefill=foam   wash stage with foam already applied
?results=1                results screen with sample data
?screen=garage|shop|settings
```

## Continuous integration

`.github/workflows/ci.yml` runs on every push and pull request:

1. downloads Godot 4.8 and the export templates,
2. imports the project and runs the headless test suite,
3. exports the web build and the Android release APK,
4. verifies the APK (package id, signature),
5. uploads `restore-bay-release.apk`, the web build, the test log and the build
   log as workflow artifacts.

The workflow installs the Android SDK packages itself and generates a throwaway
signing key for CI builds. Replace it with a repository secret
(`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_USER`, `ANDROID_KEYSTORE_PASS`)
for store-ready builds.
