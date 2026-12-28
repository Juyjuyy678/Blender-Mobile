#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Assembles the source: community base + stable Blender release + official
# Android branch + the patches in this repository.
#
#   scripts/prepare_source.sh DEST [upstream.env]
#
# Exits with 2 if a merge or patch conflicts, and with 3 if the result is not
# the stable version that was asked for.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
dest=${1:?usage: prepare_source.sh DEST [upstream.env]}
env_file=${2:-$root/upstream.env}
# shellcheck source=../upstream.env
source "$env_file"

export GIT_TERMINAL_PROMPT=0 GIT_LFS_SKIP_SMUDGE=1
log() { printf '[source] %s\n' "$*" >&2; }

[ ! -e "$dest" ] || { log "already exists: $dest"; exit 1; }
git init -q "$dest"
cd "$dest"
git config user.name "OBlender build"
git config user.email "oblender@users.noreply.github.com"
git config advice.detachedHead false

# Conflicts already resolved by hand once; git repeats them (git rerere).
git config rerere.enabled true
git config rerere.autoupdate true
mkdir -p .git/rr-cache
cp -R "$root/rr-cache/." .git/rr-cache/

git remote add origin "$BASE_REPO"
git remote add blender "$BLENDER_REPO"
log "fetching base ${BASE_COMMIT:0:10}, Blender $BLENDER_TAG and official branch ${OFFICIAL_COMMIT:0:10}"
git fetch -q --no-tags --filter=blob:none --shallow-since="$SHALLOW_SINCE" origin "$BASE_COMMIT"
git fetch -q --no-tags --filter=blob:none --shallow-since="$SHALLOW_SINCE" \
  blender "$BLENDER_TAG_COMMIT" "$OFFICIAL_COMMIT"
git checkout -q -b oblender "$BASE_COMMIT"

merge() {
  local commit=$1 what=$2
  log "merging $what"
  if ! git merge -q --no-edit -m "Merge $what" "$commit" >&2; then
    if [ -n "$(git ls-files --unmerged)" ]; then
      log "CONFLICT merging $what:"
      git diff --name-only --diff-filter=U >&2
      exit 2
    fi
    git commit -q --no-verify -m "Merge $what"
  fi
}
merge "$BLENDER_TAG_COMMIT" "Blender $BLENDER_TAG"
merge "$OFFICIAL_COMMIT" "official android branch"

for patch in "$root"/patches/*.patch; do
  log "applying $(basename "$patch")"
  if ! git am -q --3way --whitespace=nowarn "$patch" >&2; then
    log "CONFLICT in $(basename "$patch")"
    exit 2
  fi
done

if git grep -nE '^(<<<<<<<|>>>>>>>) ' -- '*.cc' '*.hh' '*.java' '*.cmake' '*.py' >&2; then
  log "conflict markers were left behind"
  exit 2
fi

# The official Android branch follows development: do not let an alpha slip in.
header=source/blender/blenkernel/BKE_blender_version.h
define() { sed -nE "s/^#define $1 +([^ ]+).*/\1/p" "$header"; }
version=$(define BLENDER_VERSION)
found="v$((version / 100)).$((version % 100)).$(define BLENDER_VERSION_PATCH)"
if [ "$found" != "$BLENDER_TAG" ] || [ "$(define BLENDER_VERSION_CYCLE)" != release ]; then
  log "the result is $found ($(define BLENDER_VERSION_CYCLE)), expected $BLENDER_TAG (release)"
  exit 3
fi
log "done: $found in $dest"
