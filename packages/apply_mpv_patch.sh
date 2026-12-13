#!/bin/bash
set -e
PATCH_FILE="$1"
echo "[apply_mpv_patch] PWD=$PWD PATCH_FILE=$PATCH_FILE"
git checkout -f HEAD -- demux/demux.c || true
git apply --ignore-whitespace --whitespace=nowarn -v "$PATCH_FILE"
