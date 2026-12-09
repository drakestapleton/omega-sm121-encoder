#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# Pure-Omega standalone verification for src/bw_enc_sm121.om and src/cubin_elf.om (zero C compiler needed).
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
cd "$ROOT"

if [ -n "${OMC:-}" ]; then
  :
elif command -v omc >/dev/null 2>&1; then
  OMC=$(command -v omc)
elif [ -x "$HOME/.local/bin/omc" ]; then
  OMC="$HOME/.local/bin/omc"
elif [ -x "$ROOT/../omega-mv/seed/out/omc" ]; then
  OMC="$ROOT/../omega-mv/seed/out/omc"
else
  echo "NOT_RUN: omc compiler not found (set OMC=/path/to/omc)" >&2
  exit 3
fi

OS=$(uname -s)
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

compile_om() {
  src="$1"
  out="$2"
  if [ "$OS" = "Darwin" ]; then
    {
      printf 'target a64macos\n'
      cat "$src"
    } | "$OMC" > "$out"
    chmod 755 "$out"
    codesign -s - -f "$out" >/dev/null 2>&1
  else
    "$OMC" < "$src" > "$out"
    chmod 755 "$out"
  fi
}

# Build a temporary buffer-cap view of cubin_elf.om (65536 elements instead of 16777216)
# so omc's 4 MiB local-array limit allows calling cubin_elf directly in standalone Omega
# without modifying committed src/cubin_elf.om.
make_cubin_view() {
  in_file="$1"
  out_file="$2"
  sed 's/16777216/65536/g' "$in_file" > "$out_file"
}

echo "=== 1. Standalone Pure-Omega Encoder + Cubin Suite (omc: $OMC) ==="
make_cubin_view src/cubin_elf.om "$TMP/cubin_view.om"
cat src/bw_enc_sm121.om "$TMP/cubin_view.om" tests/sm121_standalone_test.om > "$TMP/test_main.om"
compile_om "$TMP/test_main.om" "$TMP/test_main"
"$TMP/test_main"

echo "=== 2. Mutant Red Checks (3 Encoder + 3 Cubin Packer) ==="
run_enc_mutant() {
  name="$1"
  expr="$2"
  sed "$expr" src/bw_enc_sm121.om > "$TMP/enc_mut.om"
  if cmp -s "$TMP/enc_mut.om" src/bw_enc_sm121.om; then
    echo "FAIL mutant $name: sed expression changed nothing" >&2
    exit 1
  fi
  cat "$TMP/enc_mut.om" "$TMP/cubin_view.om" tests/sm121_standalone_test.om > "$TMP/mut.om"
  compile_om "$TMP/mut.om" "$TMP/mut_bin"
  if "$TMP/mut_bin" >/dev/null 2>&1; then
    echo "FAIL mutant $name: survived!" >&2
    exit 1
  fi
  echo "PASS mutant caught: $name"
}

run_cubin_mutant() {
  name="$1"
  expr="$2"
  sed "$expr" src/cubin_elf.om > "$TMP/cubin_mut_raw.om"
  if cmp -s "$TMP/cubin_mut_raw.om" src/cubin_elf.om; then
    echo "FAIL mutant $name: sed expression changed nothing" >&2
    exit 1
  fi
  make_cubin_view "$TMP/cubin_mut_raw.om" "$TMP/cubin_mut_view.om"
  cat src/bw_enc_sm121.om "$TMP/cubin_mut_view.om" tests/sm121_standalone_test.om > "$TMP/mut.om"
  compile_om "$TMP/mut.om" "$TMP/mut_bin"
  if "$TMP/mut_bin" >/dev/null 2>&1; then
    echo "FAIL mutant $name: survived!" >&2
    exit 1
  fi
  echo "PASS mutant caught: $name"
}

run_enc_mutant "enc-dst-shift-16-to-17" 's/^ret or base shl rb o 1 16$/ret or base shl rb o 1 17/'
run_enc_mutant "enc-hmma-bf16-flag-zero" 's/^p = 262144$/p = 0/'
run_enc_mutant "enc-nop-ctl-plus-1" 's/^const NOPC ulong 1032192$/const NOPC ulong 1032193/'

run_cubin_mutant "cubin-em-cuda-190-to-191" 's/^p16 o 18 190$/p16 o 18 191/'
run_cubin_mutant "cubin-pbase-896-to-897" 's/^const PBASE ulong 896$/const PBASE ulong 897/'
run_cubin_mutant "cubin-tkinfo-sm121-disabled" 's/^if eq smtarget m 121$/if eq smtarget m 999/'

echo "=== 3. ISA Table Regeneration Check (ops 0..79 + NOP 255) ==="
cat src/bw_enc_sm121.om tests/isa_probe.om > "$TMP/isa.om"
compile_om "$TMP/isa.om" "$TMP/isa_bin"
"$TMP/isa_bin" > "$TMP/sm121-forms.body"
if [ -f docs/sm121-forms.txt ]; then
  sed -n '5,$p' docs/sm121-forms.txt > "$TMP/committed.body"
  if ! cmp -s "$TMP/sm121-forms.body" "$TMP/committed.body"; then
    echo "FAIL: regenerated docs/sm121-forms.txt differs from committed copy" >&2
    diff -u "$TMP/committed.body" "$TMP/sm121-forms.body" | head -n 30 >&2
    exit 1
  fi
  echo "PASS isa-table: docs/sm121-forms.txt matches byte-for-byte ($(wc -l < "$TMP/sm121-forms.body" | tr -d ' ') records)"
else
  echo "INFO: docs/sm121-forms.txt not yet generated ($(wc -l < "$TMP/sm121-forms.body" | tr -d ' ') records ready)"
fi

echo "PASS ALL STANDALONE CHECKS"
