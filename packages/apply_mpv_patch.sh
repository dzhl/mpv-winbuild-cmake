#!/bin/bash
set -e
echo "[apply_mpv_patch] PWD=$PWD PATCHES=$*"
git checkout -f HEAD || true
git clean -fd || true
for PATCH_FILE in "$@"; do
    echo "[apply_mpv_patch] Applying: $PATCH_FILE"
    git apply --ignore-whitespace --whitespace=nowarn -v "$PATCH_FILE"
done
