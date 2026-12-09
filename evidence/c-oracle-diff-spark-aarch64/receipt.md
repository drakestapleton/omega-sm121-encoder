# Verification Receipt — `omega-sm121-encoder` (Host CPU-Only)

## Audit Scope

```yaml
repo: omega-sm121-encoder
verification_scope: HOST_VERIFIED
gpu_verdict: NOT_RUN
publication_status: HELD_NOT_PUBLISHED
upstream_cudapp: a53e4a39fb0746ae2b7fe00868d34b01294c8078
upstream_omega_mv: dbc6fed8c3c2a1b4351cf13c1a67652427fd5a5e
license_spdx: Apache-2.0 WITH LLVM-exception
license_sha256: c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2
```

- **Host environments verified (CPU-only):**
  - macOS Apple Silicon (`target a64macos`, `~/.local/bin/omc`): `sh scripts/test-standalone.sh` -> `PASS ALL STANDALONE CHECKS`.
  - DGX Spark AArch64 CPU (`Linux spark-b87b 7.0.0-1019-nvidia`, `/home/drakestapleton/canon/omega-mv/seed/out/omc`): `sh scripts/test-standalone.sh` -> `PASS ALL STANDALONE CHECKS`, and `CUDAPP_DIR=/home/drakestapleton/git/CUDApp.git sh scripts/test-c-oracle-diff.sh` -> `PASS ALL C-ORACLE DIFFERENTIAL TESTS`.
- **Physical GB10 GPU silicon in this standalone extraction repo:** `NOT_RUN` (zero GPU device opens; physical silicon execution is tracked upstream in `CUDApp` and `omega-mv`).
- **Publication gate:** Held locally (`NOT_PUBLISHED`) per `LEGAL_REVIEW_BRIEF.md` pending counsel review sign-off.

## Pure Seeded `OM-2` Static Audit (`omega-inspector scan --strict --json`)

| File | SHA-256 | `rc` | Verdict | Functions | `max_regs` | `reg_over` | `spill_regs` |
|---|---|---:|---|---:|---:|---:|---:|
| `src/bw_enc_sm121.om` | `25f447ea7925714ccf3e5b4bae642be7626f522cf06253e1e3f86858c1c8ff16` | `0` | `CLEAN` | `26` | `9` | `0` | `0` |
| `src/cubin_elf.om` | `608b4ec697b5e0a307347062271f8b1679f4f7b151b5e47a3effb14ce181d1ac` | `0` | `CLEAN` | `41` | `10` | `0` | `0` |
| `tests/isa_probe.om` | verified | `0` | `CLEAN` | `28` | `10` | `0` | `0` |
| `tests/sm121_standalone_test.om` | verified | `0` | `CLEAN` | `7` | `13` | `0` | `0` |

## Recorded Check Summary

1. **Standalone Pure-Omega Suite (`evidence/c-oracle-diff-spark-aarch64/standalone.log`):**
   - Encoder + guards + negative controls + `cubin_elf` (`sm_121` & `sm_86`): `PASS`.
   - 6/6 mutant red checks caught (`enc-dst-shift-16-to-17`, `enc-hmma-bf16-flag-zero`, `enc-nop-ctl-plus-1`, `cubin-em-cuda-190-to-191`, `cubin-pbase-896-to-897`, `cubin-tkinfo-sm121-disabled`).
   - Deterministic ISA table regeneration: `docs/sm121-forms.txt` matches byte-for-byte (`4,535` probe records).
2. **Spark AArch64 CPU C-Oracle Differential Suite (`evidence/c-oracle-diff-spark-aarch64/c-oracle-diff.log`):**
   - Source parity vs `CUDApp@a53e4a39fb0746ae2b7fe00868d34b01294c8078`: byte-for-byte match (`cmp -s`).
   - `make test-om-encoder`: `.om` and C byte-identical on `145` golden instructions and `14` fixture programs; 1-bit-flip red check aborts as required.
   - `make test-om-cubin`: `47/47` artifact export checks, `70/70` manifest checks, `869` cubin packer calls (`15` artifact + `854` sweep; `750` images; `111,037,984` bytes) byte-identical on return code, bytes, and error message; 1-bit-flip red check aborts as required.
