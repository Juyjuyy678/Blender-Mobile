#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Arma el código fuente: base comunitaria + versión estable de Blender + rama
# oficial de Android + los parches de este repositorio.
#
#   scripts/prepare_source.sh DESTINO [upstream.env]
#
# Sale con 2 si una fusión o un parche tiene conflictos, y con 3 si el resultado
# no es la versión estable que se pidió.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
dest=${1:?uso: prepare_source.sh DESTINO [upstream.env]}
env_file=${2:-$root/upstream.env}
# shellcheck source=../upstream.env
source "$env_file"

export GIT_TERMINAL_PROMPT=0 GIT_LFS_SKIP_SMUDGE=1
log() { printf '[fuente] %s\n' "$*" >&2; }

[ ! -e "$dest" ] || { log "ya existe: $dest"; exit 1; }
git init -q "$dest"
cd "$dest"
git config user.name "OBlender build"
git config user.email "oblender@users.noreply.github.com"
git config advice.detachedHead false

# Conflictos ya resueltos a mano una vez; git los repite solo (git rerere).
git config rerere.enabled true
git config rerere.autoupdate true
mkdir -p .git/rr-cache
cp -R "$root/rr-cache/." .git/rr-cache/

git remote add origin "$BASE_REPO"
git remote add blender "$BLENDER_REPO"
log "descargando base ${BASE_COMMIT:0:10}, Blender $BLENDER_TAG y rama oficial ${OFFICIAL_COMMIT:0:10}"
git fetch -q --no-tags --filter=blob:none --shallow-since="$SHALLOW_SINCE" origin "$BASE_COMMIT"
git fetch -q --no-tags --filter=blob:none --shallow-since="$SHALLOW_SINCE" \
  blender "$BLENDER_TAG_COMMIT" "$OFFICIAL_COMMIT"
git checkout -q -b oblender "$BASE_COMMIT"

merge() {
  local commit=$1 what=$2
  log "fusionando $what"
  if ! git merge -q --no-edit -m "Merge $what" "$commit" >&2; then
    if [ -n "$(git ls-files --unmerged)" ]; then
      log "CONFLICTO al fusionar $what:"
      git diff --name-only --diff-filter=U >&2
      exit 2
    fi
    git commit -q --no-verify -m "Merge $what"
  fi
}
merge "$BLENDER_TAG_COMMIT" "Blender $BLENDER_TAG"
merge "$OFFICIAL_COMMIT" "official android branch"

for patch in "$root"/patches/*.patch; do
  log "aplicando $(basename "$patch")"
  if ! git am -q --3way --whitespace=nowarn "$patch" >&2; then
    log "CONFLICTO en $(basename "$patch")"
    exit 2
  fi
done

if git grep -nE '^(<<<<<<<|>>>>>>>) ' -- '*.cc' '*.hh' '*.java' '*.cmake' '*.py' >&2; then
  log "quedaron marcas de conflicto"
  exit 2
fi

# La rama oficial de Android sigue el desarrollo: que no cuele una versión alfa.
header=source/blender/blenkernel/BKE_blender_version.h
define() { sed -nE "s/^#define $1 +([^ ]+).*/\1/p" "$header"; }
version=$(define BLENDER_VERSION)
found="v$((version / 100)).$((version % 100)).$(define BLENDER_VERSION_PATCH)"
if [ "$found" != "$BLENDER_TAG" ] || [ "$(define BLENDER_VERSION_CYCLE)" != release ]; then
  log "el resultado es $found ($(define BLENDER_VERSION_CYCLE)), se esperaba $BLENDER_TAG (release)"
  exit 3
fi
log "listo: $found en $dest"
