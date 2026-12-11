#!/usr/bin/env bash
# Kotlin compile leg (T647): compile every Kotlin source in
# :app and :core without building an APK.
#
# Before this, Kotlin only compiled inside the full Android
# build, which is not a required PR check -- a Kotlin break
# could merge green and only surface at release-build time.
# Debug variant on purpose: the release variant demands release
# signing (android/app/build.gradle.kts refuses unsigned
# release), and signing material must never enter a regression
# job. Kotlin compilation is identical across variants here.
#
# Excluded tasks, explicitly: verifyRuntimeAssets (first-launch
# data files, verified by the shipping build), copyNativeLibs
# (Go core .so staging, likewise), compileFlutterBuildDebug
# (Dart AOT; `flutter pub get` already generated the plugin
# registrant the Kotlin sources compile against).
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

command -v flutter >/dev/null || { echo "flutter not on PATH" >&2; exit 1; }
command -v java >/dev/null || { echo "java (17) not on PATH" >&2; exit 1; }
sdk_root="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
if [[ -z "$sdk_root" || ! -d "$sdk_root" ]]; then
  echo "ANDROID_SDK_ROOT/ANDROID_HOME must point at an Android SDK" >&2
  exit 1
fi
flutter_root="$(dirname "$(dirname "$(command -v flutter)")")"

flutter pub get --enforce-lockfile

# local.properties is gitignored machine state; write exactly the
# two paths Gradle needs (settings.gradle.kts requires flutter.sdk).
{
  printf 'flutter.sdk=%s\n' "$flutter_root"
  printf 'sdk.dir=%s\n' "$sdk_root"
} > android/local.properties

# The Gradle wrapper is gitignored in this repo (Flutter copies it
# in during a full build). Recreate it from the Flutter SDK's own
# wrapper jar; the distribution version is the one Flutter 3.47.7
# / AGP 9.1.0 ship with -- if either is bumped, this pin must move
# with it and a mismatch fails loudly in Gradle, not silently.
if [[ ! -x android/gradlew ]]; then
  cp -r "$flutter_root/bin/cache/artifacts/gradle_wrapper/." android/
  chmod +x android/gradlew
fi
if [[ ! -f android/gradle/wrapper/gradle-wrapper.properties ]]; then
  mkdir -p android/gradle/wrapper
  cat > android/gradle/wrapper/gradle-wrapper.properties <<'EOF'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-9.3.1-all.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF
fi

cd android
./gradlew :app:compileDebugKotlin :core:compileDebugKotlin \
  -x verifyRuntimeAssets -x copyNativeLibs -x compileFlutterBuildDebug \
  --console=plain
