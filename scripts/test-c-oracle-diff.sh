#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Differential verification of src/bw_enc_sm121.om and src/cubin_elf.om against
# the retained C oracles in pinned CUDApp@a53e4a39fb0746ae2b7fe00868d34b01294c8078.
# CPU-only host check (does not open or touch the GB10 GPU).
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

PINNED_CUDAPP_COMMIT="a53e4a39fb0746ae2b7fe00868d34b01294c8078"
CUDAPP_URL="${CUDAPP_REPO_URL:-https://interplane.io/drakestapleton/CUDApp.git}"
CUDAPP_SRC="${CUDAPP_DIR:-}"

WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

if [ -n "$CUDAPP_SRC" ]; then
  if [ ! -d "$CUDAPP_SRC/.git" ] && [ ! -f "$CUDAPP_SRC/HEAD" ]; then
    echo "error: CUDAPP_DIR ($CUDAPP_SRC) is not a git repository" >&2
    exit 2
  fi
  git clone --no-checkout "$CUDAPP_SRC" "$WORK/CUDApp"
else
  git clone --no-checkout "$CUDAPP_URL" "$WORK/CUDApp"
fi

git -C "$WORK/CUDApp" checkout -q "$PINNED_CUDAPP_COMMIT"

echo "=== 1. Byte-for-byte source parity vs CUDApp@$PINNED_CUDAPP_COMMIT ==="
cmp -s src/bw_enc_sm121.om "$WORK/CUDApp/om/encoder/bw_enc_sm121.om" || {
  echo "FAIL: src/bw_enc_sm121.om differs from pinned CUDApp" >&2
  exit 1
}
cmp -s src/cubin_elf.om "$WORK/CUDApp/om/cubin/cubin_elf.om" || {
  echo "FAIL: src/cubin_elf.om differs from pinned CUDApp" >&2
  exit 1
}
echo "PASS source parity: src/bw_enc_sm121.om and src/cubin_elf.om match CUDApp@$PINNED_CUDAPP_COMMIT byte-for-byte"

JOBS=$(nproc 2>/dev/null || echo 4)

echo "=== 2. Encoder C-oracle differential suite (make test-om-encoder) ==="
make -j"$JOBS" -C "$WORK/CUDApp" OUT_DIR=build-diff test-om-encoder

echo "=== 3. Cubin packer C-oracle differential suite (make test-om-cubin) ==="
make -j"$JOBS" -C "$WORK/CUDApp" OUT_DIR=build-diff test-om-cubin

echo "PASS ALL C-ORACLE DIFFERENTIAL TESTS"
