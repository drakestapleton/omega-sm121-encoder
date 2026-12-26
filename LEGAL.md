# Legal Provenance & Exclusions

## Interoperability Scope

This repository extracts two pure-Omega units (`src/bw_enc_sm121.om` and `src/cubin_elf.om`) created to emit machine code and ELF64 cubin containers for hardware owned by the author (NVIDIA DGX Spark GB10, `sm_121`).

No NVIDIA source code is copied here. The instruction encodings and container fields were independently implemented from:
- Public documentation (ELF64 standard, NVIDIA open kernel module headers under MIT at `NVIDIA/open-gpu-kernel-modules` tag `580.173.02`, linked by reference only).
- Open-source compiler references (Mesa NAK, MIT license; no Mesa source code copied).
- Offline verification against probe kernels written by the author, compiled with `nvcc 13.0.88`, inspected with `nvdisasm 13.0`, and validated on owned DGX Spark GB10 hardware (note: live chip runs live upstream in `CUDApp` / `omega-mv`; physical silicon execution in this standalone extraction repo is `NOT_RUN`).

## Explicitly Excluded Material

| Excluded | Reason | Present Here Instead |
|---|---|---|
| NVIDIA binaries (`nvidia.ko`, GSP firmware, `libcuda`, `nvcc`/`ptxas` cubins) | Proprietary / NVIDIA-licensed binaries | None |
| Raw `cuobjdump` or `nvdisasm` dumps of NVIDIA-compiled binaries | Output of CUDA toolkit binaries under CUDA EULA | Derived bitfield tables (`docs/sm121-forms.txt`) generated solely by probing `src/bw_enc_sm121.om` |
| NVIDIA PDFs, manuals, or PTX ISA copies | NVIDIA copyright | Citations only |
| NVIDIA MIT open-module C headers | Outside repository scope (zero `.c`/`.h` files here) | Referenced by tag `580.173.02` |
| NDA or NVIDIA developer-program material | Confidential / not public | None |

## License

The first-party software and accompanying documentation use the [MIT License](LICENSE). The two units copied at the revisions in [UPSTREAM_PIN.tsv](UPSTREAM_PIN.tsv) retain their original notices. See [NOTICE](NOTICE).

NVIDIA, CUDA, Blackwell, and DGX Spark are trademarks of NVIDIA Corporation. This project is not affiliated with, sponsored by, or endorsed by NVIDIA.
