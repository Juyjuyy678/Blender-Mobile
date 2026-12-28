#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Builds the APK from the source left by prepare_source.sh.
#
#   OBLENDER_BUILD=3 scripts/build_apk.sh SOURCE BUILD_DIR OUTPUT_APK
#
# Needs Linux x86-64, git-lfs, ninja, GCC 14, JDK 21, ANDROID_HOME, JAVA_HOME and
# ANDROID_NDK_ROOT (NDK r30). Uses ccache when it is in the PATH.
set -euo pipefail

src=$(cd "${1:?missing SOURCE}" && pwd)
mkdir -p "${2:?missing BUILD_DIR}"
build=$(cd "$2" && pwd)
out=${3:?missing OUTPUT_APK}
: "${ANDROID_HOME:?}" "${ANDROID_NDK_ROOT:?}" "${JAVA_HOME:?}" "${OBLENDER_BUILD:?}"
export ANDROID_HOME ANDROID_NDK_ROOT JAVA_HOME OBLENDER_BUILD GIT_TERMINAL_PROMPT=0
log() { printf '\n[apk] %s\n' "$*" >&2; }

# projects.blender.org is public but asks for a user for LFS; empty is enough.
# Only for that server.
pb() {
  git -c "credential.https://projects.blender.org.helper=!f() { echo username=; echo password=; }; f" "$@"
}
log "LFS files and Blender's prebuilt libraries"
unset GIT_LFS_SKIP_SMUDGE
pb -C "$src" lfs pull
for lib in lib/android_arm64 lib/linux_x64; do
  # .gitmodules has "update = none" for the desktop libraries.
  pb -c "submodule.$lib.update=checkout" -C "$src" submodule update --init --depth 1 "$lib"
  pb -C "$src/$lib" lfs pull
  [ -n "$(ls -A "$src/$lib")" ] || { log "$lib is empty"; exit 1; }
done

# The prebuilt OpenImageDenoise is shared and cannot load from an APK, which left
# Cycles without denoising. API 29 = Android 10, same as everything else.
log "static OpenImageDenoise"
oidn=$(ANDROID_API=29 bash "$src/build_files/android/build_oidn.sh" |
  sed -n 's/^BLENDER_ANDROID_OIDN_ROOT=//p')
[ -f "$oidn/lib/libOpenImageDenoise_core.a" ] || { log "OpenImageDenoise was not built"; exit 1; }

# The code generators run on the host and need GCC 14 or later.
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
