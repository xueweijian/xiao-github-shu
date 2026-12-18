#!/usr/bin/env bash
# Build an installable APK for the gituncle Flutter app on a local Linux x64 machine.
# No sudo required; JDK 17 and Android SDK are installed into the user's home dir.
# Without a release keystore the APK is debug-signed (local install/test only; NOT for store distribution).
#
# Usage:
#   bash scripts/build-apk-local.sh [release|debug]
#   default: release (falls back to debug signing automatically when key.properties is absent)
set -euo pipefail

MODE="${1:-release}"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="$REPO_ROOT/apps/app"

# ---- 1. JDK 17 (Temurin) ----------------------------------------------------
export JAVA_HOME="${JAVA_HOME:-$HOME/jdk17}"
if [ ! -x "$JAVA_HOME/bin/java" ] || ! "$JAVA_HOME/bin/java" -version 2>&1 | grep -q '"17'; then
  echo "[1/4] Installing Temurin JDK 17 to $JAVA_HOME"
  mkdir -p "$HOME/jdk17"
  curl -fL -o /tmp/jdk17.tar.gz \
    "https://api.adoptium.net/v3/binary/latest/17/ga/linux/x64/jdk/hotspot/normal/eclipse"
  tar -xzf /tmp/jdk17.tar.gz -C "$HOME/jdk17" --strip-components=1
fi
export PATH="$JAVA_HOME/bin:$PATH"
java -version

# ---- 2. Android SDK ----------------------------------------------------------
export ANDROID_HOME="${ANDROID_HOME:-$HOME/android-sdk}"
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH"

if [ ! -x "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" ]; then
  echo "[2/4] Installing Android cmdline-tools"
  mkdir -p "$ANDROID_HOME/cmdline-tools"
  curl -fL -o /tmp/cmdtools.zip \
    "https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
  unzip -q /tmp/cmdtools.zip -d "$ANDROID_HOME/cmdline-tools"
  mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
fi

yes | sdkmanager --licenses >/dev/null
# compileSdk/targetSdk for this Flutter 3.50.3 app: 36; a plugin may also request platform 35.
sdkmanager "platform-tools" "platforms;android-36" "platforms;android-35" "build-tools;36.0.0"

# ---- 3. Flutter toolchain ----------------------------------------------------
export PATH="$HOME/sdk/flutter/bin:$PATH"
flutter config --android-sdk "$ANDROID_HOME" --jdk-dir "$JAVA_HOME"
flutter doctor -v

# ---- 4. Build APK ------------------------------------------------------------
cd "$APP_DIR"
flutter pub get
# Gradle heap capped for low-RAM machines; daemon disabled for one-shot builds.
export GRADLE_OPTS="-Xmx1536m -Dorg.gradle.jvmargs=-Xmx1536m -Dorg.gradle.daemon=false"

if [ "$MODE" = "debug" ]; then
  flutter build apk --debug
  APK="build/app/outputs/flutter-apk/app-debug.apk"
else
  flutter build apk --release
  APK="build/app/outputs/flutter-apk/app-release.apk"
fi

mkdir -p "$REPO_ROOT/dist"
VERSION="$(grep '^version:' pubspec.yaml | awk '{print $2}')"
OUT="$REPO_ROOT/dist/gituncle-${VERSION}-debug-signed.apk"
cp "$APK" "$OUT"

echo
echo "Done: $OUT"
echo "Install: adb install -r \"$OUT\"  (or copy the file to the phone and open it)."
echo "NOTE: this APK is debug-signed, for local install/testing only; NOT for store distribution."
