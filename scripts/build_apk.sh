#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Compila el APK a partir del código que dejó prepare_source.sh.
#
#   OBLENDER_BUILD=3 scripts/build_apk.sh CODIGO CARPETA_DE_COMPILACION APK_DE_SALIDA
#
# Necesita Linux x86-64, git-lfs, ninja, GCC 14, JDK 21, ANDROID_HOME y
# ANDROID_NDK_ROOT (NDK r30). Con ccache en el PATH, lo usa.
set -euo pipefail

src=$(cd "${1:?falta CODIGO}" && pwd)
mkdir -p "${2:?falta CARPETA_DE_COMPILACION}"
build=$(cd "$2" && pwd)
out=${3:?falta APK_DE_SALIDA}
: "${ANDROID_HOME:?}" "${ANDROID_NDK_ROOT:?}" "${JAVA_HOME:?}" "${OBLENDER_BUILD:?}"
export ANDROID_HOME ANDROID_NDK_ROOT JAVA_HOME OBLENDER_BUILD GIT_TERMINAL_PROMPT=0
log() { printf '\n[apk] %s\n' "$*" >&2; }

# projects.blender.org es público pero pide usuario para LFS; vacío basta. Solo
# para ese servidor.
pb() {
  git -c "credential.https://projects.blender.org.helper=!f() { echo username=; echo password=; }; f" "$@"
}
log "archivos LFS y bibliotecas precompiladas de Blender"
unset GIT_LFS_SKIP_SMUDGE
pb -C "$src" lfs pull
for lib in lib/android_arm64 lib/linux_x64; do
  # .gitmodules trae "update = none" para las bibliotecas de escritorio.
  pb -c "submodule.$lib.update=checkout" -C "$src" submodule update --init --depth 1 "$lib"
  pb -C "$src/$lib" lfs pull
  [ -n "$(ls -A "$src/$lib")" ] || { log "$lib quedó vacío"; exit 1; }
done

# El OpenImageDenoise precompilado es compartido y no puede cargarse desde un
# APK, así que Cycles se quedaba sin reducción de ruido. API 29 = Android 10,
# igual que el resto.
log "OpenImageDenoise estático"
oidn=$(ANDROID_API=29 bash "$src/build_files/android/build_oidn.sh" |
  sed -n 's/^BLENDER_ANDROID_OIDN_ROOT=//p')
[ -f "$oidn/lib/libOpenImageDenoise_core.a" ] || { log "no se generó OpenImageDenoise"; exit 1; }

# Los generadores de código corren en el PC y piden GCC 14 o posterior.
export CC=${CC:-gcc-14} CXX=${CXX:-g++-14}
goals=(android arm64 ninja)
if command -v ccache >/dev/null; then goals+=(ccache); fi

log "libblender.so"
make -C "$src" "${goals[@]}" BUILD_DIR="$build" NPROCS="$(nproc)" \
  ANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" \
  BUILD_CMAKE_ARGS="-DTEST_PYTHON_EXE=$(command -v python3) -DANDROID_OIDN_ROOT=$oidn"

log "APK"
cmake --build "$build" --target gradle_assemble
mkdir -p "$(dirname "$out")"
cp "$build/gradle/app/build/outputs/apk/release/app-release.apk" "$out"
ls -lh "$out" >&2
