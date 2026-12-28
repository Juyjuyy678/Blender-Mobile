#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Checks that the APK is the one meant to be published.
#   scripts/verify_apk.sh APK BUILD_NUMBER VERSION
set -euo pipefail
apk=$1 number=$2 version=$3
aapt2=$(find "$ANDROID_HOME/build-tools" -name aapt2 | sort -V | tail -1)
info=$("$aapt2" dump badging "$apk")
fail=0
expect() {
  if grep -qE "$2" <<<"$info"; then echo "ok: $1"; else echo "BAD: $1"; fail=1; fi
}
expect "own app ID" "^package: name='org\.oblender\.android' "
expect "version name $version-android.$number" "versionName='${version//./\\.}-android\.$number'"
expect "growing version code" "versionCode='1[0-9]{6}$(printf '%02d' "$number")'"
expect "Android 10 or later" "^(minSdkVersion|sdkVersion):'29'"
expect "arm64 only" "^native-code: 'arm64-v8a'"
if grep -q '^application-debuggable' <<<"$info"; then echo "BAD: it is debuggable"; fail=1; fi
libs=$(unzip -Z1 "$apk")
for lib in libblender.so libSDL3.so libc++_shared.so; do
  if grep -qx "lib/arm64-v8a/$lib" <<<"$libs"; then echo "ok: $lib"; else echo "BAD: missing $lib"; fail=1; fi
done
exit $fail
