# Legal Review Brief — Pre-Promotion Counsel Checklist (`omega-sm121-encoder`)

> **Action Required Before External Promotion:** Have IP / open-source counsel review the provenance facts and the four questions below before announcing or promoting `omega-sm121-encoder` to third-party driver communities.

## 1. Factual Summary of What Is in This Repository

1. **`src/bw_enc_sm121.om` (679 lines):** Pure-Omega instruction encoder mapping an internal 80-opcode IR (`0..79` + `NOP 255`) to 128-bit `sm_121` instruction words. Contains zero NVIDIA text, zero NVIDIA disassembly strings, and zero NVIDIA source code; constants are decimal representations of instruction bitfields.
2. **`src/cubin_elf.om` (609 lines):** Pure-Omega ELF64 container writer packing instruction bytes, section headers, `.nv.info.<fn>` parameter metadata, and `.note.nv.tkinfo` (`sm_121`) into a cubin ELF image.
3. **`docs/sm121-forms.txt` (4,539 lines):** Machine-readable bitfield table generated solely by `tests/isa_probe.om` probing `src/bw_enc_sm121.om` (no NVIDIA binary is invoked during generation).
4. **How the encodings were originally determined (in upstream `CUDApp` / `omega-mv`):**
   - Author wrote original tiny CUDA probe kernels, compiled them offline with `nvcc 13.0.88`, and inspected the resulting instruction words with `nvdisasm 13.0 -b SM121` on author-owned hardware.
   - Cross-referenced public open-source Mesa NAK (MIT license) where encodings overlapped with prior architectures (`sm_70`..`sm_90`).
   - Verified empirically on owned DGX Spark GB10 silicon.
   - No raw `nvdisasm`/`cuobjdump` output, no NVIDIA binaries, and no NDA documentation are shipped in this repository.

## 2. Specific Questions for Counsel

### Question 1 — CUDA Toolkit EULA §2.1.2 vs. Statutory Interoperability Exceptions
- **Risk area:** The NVIDIA CUDA Toolkit End User License Agreement restricts reverse engineering, decompiling, or disassembling the Software (and some readings assert restrictions against using `nvcc`/`nvdisasm` to build competing toolkits).
- **Counter-arguments to evaluate:**
  - *Interoperability safe harbors:* U.S. **17 U.S.C. § 1201(f)** (reverse engineering for interoperability of an independently created computer program) and EU **Software Directive 2009/24/EC Art. 6** (decompilation/observation necessary to achieve interoperability, which voids contrary contractual clauses under Art. 8).
  - *Scope of EULA vs. output inspection:* Inspecting instruction bit layouts of **author-written probe kernels** compiled to run on author-owned hardware (`sm_121`) vs. disassembling NVIDIA's proprietary libraries/driver binaries.
- **Counsel ask:** Confirm whether publishing the standalone encoder and derived `docs/sm121-forms.txt` creates material EULA breach exposure in the US/EU, and what disclaimer/framing minimizes risk.

### Question 2 — Copyrightability, Merger Doctrine, and Fair Use for ISA Encodings & ELF Containers
- **Doctrine to evaluate:**
  - *Uncopyrightable functional specifications / Merger doctrine (17 U.S.C. § 102(b)):* Hardware instruction opcodes, register bitfields, and ELF64 header/section layouts required for the GB10 silicon and loader to execute machine code are uncopyrightable facts/methods of operation or merged with their functional expression.
  - *Interoperability precedent:* *Sega Enterprises Ltd. v. Accolade, Inc.*, *Sony Computer Entertainment, Inc. v. Connectix Corp.*, and *Google LLC v. Oracle America, Inc.*
- **Counsel ask:** Confirm that `bw_enc_sm121.om`, `cubin_elf.om`, and `docs/sm121-forms.txt` contain no protectable NVIDIA expression.

### Question 3 — Clean-Room Re-Implementation Option Before Broad Promotion
- **Technical option available:** If counsel prefers strict clean-room isolation between the party who invoked `nvcc`/`nvdisasm` and the publicly promoted encoder source:
  - Party A maintains/audits `docs/sm121-forms.txt` (pure mathematical bitfield specification: fixed bits, masks, field bit positions, control words) plus the `sm_121` ELF layout specification.
  - Party B (with zero access to CUDA toolkit binaries or NVIDIA docs) writes a fresh clean-room encoder from `docs/sm121-forms.txt` and validates it exclusively against `test-standalone.sh` and physical GB10 hardware execution.
- **Counsel ask:** Is the current direct extraction (`Apache-2.0 WITH LLVM-exception`) sufficient to promote after review, or do you recommend executing the clean-room `docs/sm121-forms.txt` re-implementation step first?

### Question 4 — License, Patent Grant, and Trademark Notice Adequacy
- **Current posture:** `Apache-2.0 WITH LLVM-exception` (`LICENSE`) + Section 6 trademark notice + NVIDIA non-affiliation disclaimer (`NOTICE`, `LEGAL.md`).
- **Counsel ask:** Confirm `Apache-2.0 WITH LLVM-exception` + `NOTICE` is appropriate for open GPU-driver downstream consumers (e.g., Mesa/LLVM ecosystems, which are MIT/Apache-2.0-with-LLVM-exception compatible).

## 3. Hold Status

- **Local repository created and verified (host CPU standalone + C-oracle differential `HOST_VERIFIED`; physical GB10 silicon in this repo `NOT_RUN`):** `/Users/drakestapleton/workspace/omega-sm121-encoder`
- **Public push / Interplane catalog / GitHub mirror / community announcement:** **HELD (`NOT_PUBLISHED`)** pending counsel review sign-off.
