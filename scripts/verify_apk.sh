#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Comprueba que el APK es el que se quería publicar.
#   scripts/verify_apk.sh APK NUMERO_DE_COMPILACION VERSION
set -euo pipefail
apk=$1 number=$2 version=$3
aapt2=$(find "$ANDROID_HOME/build-tools" -name aapt2 | sort -V | tail -1)
info=$("$aapt2" dump badging "$apk")
fail=0
expect() {
  if grep -qE "$2" <<<"$info"; then echo "bien: $1"; else echo "MAL: $1"; fail=1; fi
}
expect "identificador propio" "^package: name='org\.oblender\.android' "
expect "nombre de versión $version-android.$number" "versionName='${version//./\\.}-android\.$number'"
expect "número de versión creciente" "versionCode='1[0-9]{6}$(printf '%02d' "$number")'"
expect "Android 10 o posterior" "^(minSdkVersion|sdkVersion):'29'"
expect "solo arm64" "^native-code: 'arm64-v8a'"
if grep -q '^application-debuggable' <<<"$info"; then echo "MAL: es depurable"; fail=1; fi
libs=$(unzip -Z1 "$apk")
for lib in libblender.so libSDL3.so libc++_shared.so; do
  if grep -qx "lib/arm64-v8a/$lib" <<<"$libs"; then echo "bien: $lib"; else echo "MAL: falta $lib"; fail=1; fi
done
exit $fail
