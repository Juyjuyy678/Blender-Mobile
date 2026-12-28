#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-or-later
#
# Looks for new versions and leaves upstream.env at the newest combination that
# merges. Writes the ones that conflicted to $REPORT.
#
# The community base is only updated with INCLUDE_BASE=true: it is third-party
# code that would go out under this repository's signature, so look at it first.
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
REPORT=${REPORT:-/dev/stdout}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# shellcheck source=../upstream.env
source "$root/upstream.env"

latest_tag() {
  git ls-remote --tags "$BLENDER_REPO" 'refs/tags/v[0-9]*' |
    awk '{sub("refs/tags/","",$2); print $2, $1}' |
    grep -E '^v[0-9]+\.[0-9]+\.[0-9]+(\^\{\})? ' | sort -V | tail -1
}
branch_head() { git ls-remote "$1" "refs/heads/$2" | cut -f1; }

# try NAME KEY=VALUE...  -> updates upstream.env if the combination works.
try() {
  local what=$1 pair status=0
  shift
  cp "$root/upstream.env" "$work/candidate.env"
  for pair in "$@"; do
    sed -i "s|^${pair%%=*}=.*|$pair|" "$work/candidate.env"
  done
  rm -rf "$work/src"
  "$root/scripts/prepare_source.sh" "$work/src" "$work/candidate.env" 2>"$work/log" || status=$?
  if [ $status -eq 0 ]; then
    cp "$work/candidate.env" "$root/upstream.env"
    echo "updated: $what" >&2
  else
    echo "failed: $what (exit $status)" >&2
    tail -20 "$work/log" >&2
    # 3 = the official branch has moved on to an alpha. Normal, not a failure.
    if [ $status -ne 3 ]; then
      { echo "### $what"; echo '```'; tail -20 "$work/log"; echo '```'; } >>"$REPORT"
    fi
  fi
}

read -r tag tag_commit <<<"$(latest_tag)"
tag=${tag%^\{\}}
if [ "$tag" != "$BLENDER_TAG" ] &&
   [ "$(printf '%s\n' "$tag" "$BLENDER_TAG" | sort -V | tail -1)" = "$tag" ]; then
  try "Blender $tag" "BLENDER_TAG=$tag" "BLENDER_TAG_COMMIT=$tag_commit"
fi

official=$(branch_head "$BLENDER_REPO" "$OFFICIAL_BRANCH")
if [ -n "$official" ] && [ "$official" != "$OFFICIAL_COMMIT" ]; then
  try "official Android branch ${official:0:10}" "OFFICIAL_COMMIT=$official"
fi

base=$(branch_head "$BASE_REPO" "$BASE_BRANCH")
if [ -n "$base" ] && [ "$base" != "$BASE_COMMIT" ]; then
  if [ "${INCLUDE_BASE:-false}" = true ]; then
    try "community base ${base:0:10}" "BASE_COMMIT=$base"
  else
    echo "there is a newer community base (${base:0:10}); use INCLUDE_BASE=true" >&2
  fi
fi
