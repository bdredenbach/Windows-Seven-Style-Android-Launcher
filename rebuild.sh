#!/usr/bin/env bash
# Run from a full Git clone. All writes go to a new directory or normal tool caches.
set -euo pipefail
cd "$(dirname "$0")"
base=d4aa956cd1b1c32e834c46a89b0908d7e775e475
expected_tree=8e9b246d65985bd21fcd533ed4c42f58eaacd6ef
case "${1:-check}" in
  check) [[ $# -le 1 ]] || exit 2 ;;
  build) [[ $# -eq 2 && -n "$2" ]] || { echo "Pass a new output directory" >&2; exit 2; } ;;
  *) echo "Usage: bash rebuild.sh [check | build NEW_DIRECTORY]" >&2; exit 2 ;;
esac
actual=$(git rev-parse --verify "$base^{tree}")
[[ "$actual" == "$expected_tree" ]] || { echo "Source tree mismatch" >&2; exit 1; }
git fsck --full --no-dangling "$base"
for file in 'gradlew' \
            'gradle/wrapper/gradle-wrapper.jar' \
            'gradle/wrapper/gradle-wrapper.properties' \
            'app/build.gradle' \
            'app/src/main/AndroidManifest.xml'
do
  [[ "$(git cat-file -t "$base:$file")" == blob && "$(git cat-file -s "$base:$file")" -gt 0 ]] || {
    echo "Required file missing or empty: $file" >&2
    exit 1
  }
done
echo "Verified pinned Git source for Windows-Seven-Style-Android-Launcher at $base"
[[ "${1:-check}" == build ]] || exit 0
out=$2
[[ "$out" == /* ]] || out="$PWD/$out"
mkdir -- "$out"
git archive --format=tar "$base" | tar -xf - -C "$out"
cd "$out"
bash gradlew --no-daemon :app:assembleDebug
test -s 'app/build/outputs/apk/debug/app-debug.apk'
echo "Debug APK: $PWD/app/build/outputs/apk/debug/app-debug.apk"
if command -v apksigner >/dev/null; then
  apksigner verify --print-certs 'app/build/outputs/apk/debug/app-debug.apk'
else
  echo 'Use the Android SDK apksigner to verify the debug certificate before testing.'
fi
