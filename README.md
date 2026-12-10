# `omega-drv` — Sealed Bare-Metal Silicon Appliance Engine (`OMDRV01`)

**Loop 4 — Sealed Single-Purpose Silicon Appliances:** `omega-drv` is the pure seeded Omega (`OM-2`) driver-kernel engine for whole-boot, zero-OS, zero-C bare-metal EFI (`OMDRV_QEMU.EFI`) and userspace-VFIO silicon appliances. Instead of layering an AI runtime on top of a general-purpose Linux kernel, C `.ko` modules, `libc`, and an interactive shell, `omega-drv` compiles declarative `.omdrv` hardware contracts directly into sealed single-purpose silicon control planes where no shell, no `libc`, no `.ko` module, and no unverified syscall surface exists to exploit.

Think of `omega-drv` as a **flight-envelope computer for an AlphaZero-style deterministic self-play habitat on bare silicon**: agents and compilers express hardware intent for GPUs, NVMe drives, 10GbE NICs, USB controllers, RDMA queue pairs, display KMS scanout, or future CXL fabrics in plain-text `.omdrv` contracts, and the `OM-2` engine proves all 9 hardware safety invariants before a single byte touches MMIO or DMA—with **zero C, zero `gcc`, zero Python, and zero `.ko` kernel modules**.

For example, onboarding a new CXL 4.0 NPU takes **one tab-separated row** in [`tables/devices.tsv`](tables/devices.tsv) and one 20-line contract in [`contracts/future_cxl4_npu_2035.omdrv`](contracts/future_cxl4_npu_2035.omdrv)—no compiler rebuild required. On NVIDIA DGX Spark (Blackwell GB10 / SM121), the same zero-CUDA, zero-`.ko` engine drives all 48 SMs (384 warps) up to **`991.227 TFLOP/s`** (`OMMA.SF.SP.168128` NVFP4 2:4 sparse) and **`236.240 GB/s`** (`99.72%` of measured LPDDR5X DRAM ceiling) with `XID_DELTA=0` and `NVIDIA_MODS=0`.

### Non-Negotiable Epistemic Floor

Every claim, kernel, and contract in `omega-drv` is gated fail-closed:
- **Lean 4:** `0 sorry`, `0 native_decide`, `-DwarningAsError=true`, standard core axioms only, plus mandatory load-bearing broken-model negative controls (`21/21` refuted).
- **Mutation & Tamper Kills:** Adversarial fault injection (`17/17` distinct refusal codes), 1-byte tamper (`rc=12`), and stall-shave (`rc=17`) controls must fail closed.
- **Deterministic Hardware Parity:** Multi-node bit-exact parity across Apple Silicon and DGX Spark, `XID_DELTA=0` on live GB10 silicon, and explicit `OPEN` / `NOT_RUN` / `NOT_QUALIFIED` boundaries (`amd-cdna3`, `intel-xe`, `intel-xe3` `gpu_silicon=NOT_RUN`).

---

## Architecture at a Glance

```text
tables/chips.tsv (27 chips)  +  tables/devices.tsv (18 devices)
                         │
                         ▼
      contracts/*.omdrv (14 Declarative OMDRV01 Contracts)
                         │
                         ▼
  src/omdrv_schema.om ──► src/omdrv_aegis_check.om (INV-1..9 + SHA-256)
                         │
                         ▼
          src/omdrv_cc.om (Unified Proof-Carrying CLI)
     ┌───────────────────┼───────────────────┬───────────────────┐
     ▼                   ▼                   ▼                   ▼
Live Spark IORT    QEMU AArch64        Lean 4 Proofs      48-SM GB10
& PCIe Discovery   9 Subsystems +      (23 thms + 21      Campaigns A–H
(Read-Only)        10 Neg Controls     neg controls)      + EXP-003/004
```

---

## Verified Status Matrix

| Subsystem | Scope / Verdict | Evidence & Key Metrics |
|---|---|---|
| **Zero-Recompile Hardware Tables** | **`PASS` (MacBook & Spark)** | [`tables/chips.tsv`](tables/chips.tsv) (`27` chips, corrected GB10 `l2_kb=24576`, `spark-ring` `l2_kb=49152`), [`tables/devices.tsv`](tables/devices.tsv) (`18` cols, `18` devices). |
| **Pure-OM-2 `OMDRV01` Verifier & CLI (INV-1..9)** | **`PASS` (Bit-Exact Parity)** | [`src/omdrv_discover.om`](src/omdrv_discover.om), [`src/omdrv_schema.om`](src/omdrv_schema.om) (`4/4`), [`src/omdrv_aegis_check.om`](src/omdrv_aegis_check.om) (`11/11` incl. NIST SHA-256 & INV-1..9 neg controls including real-silicon `QMD SMEM=0` guard), [`src/omdrv_cc.om`](src/omdrv_cc.om) (`4/4`, `emit-all 14/14` SHA-256 `3cda04ec...` identical on MacBook & Spark). All `11/11` `.om` files pass `omega-inspector scan --strict --json` (`rc=0 CLEAN`). |
| **Live Spark Read-Only Discovery** | **`PASS` (DGX Spark)** | [`receipts/spark_live_discovery.txt`](receipts/spark_live_discovery.txt): `IORT len=3904 rev=6 nodes=68`, `RMR idx=50 remap_permitted=1`, 4 live PCIe EPs (`144d:a810`, `10ec:8127`, `14c3:7925`, `10de:2e12`), Group 20 reserved regions. |
| **Lean 4 Formal Safety Proofs** | **`PASS` (MacBook 4.32.2 & Spark 4.36.0)** | [`proofs/OmegaDrvUniversalSafety.lean`](proofs/OmegaDrvUniversalSafety.lean) (`14` theorems + `11` `neg_ctrl_*`) & [`proofs/OmegaDrvSm121Silicon.lean`](proofs/OmegaDrvSm121Silicon.lean) (`9` theorems + `10` `neg_ctrl_*`, incl. `sm121_qmd_smem_guard`, `sm121_lop3_w4_exact`, `sm121_persistent_cta_progress`): **23 theorems**, `broken_model_controls` (`21/21` refuted negative controls), `-DwarningAsError=true`, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`. |
| **QEMU AArch64 Live Driver Gate** | **`PASS` (Spark QEMU)** | [`qemu/omdrv_qemu_efi.om`](qemu/omdrv_qemu_efi.om) (`158,720 B` `OMDRV_QEMU.EFI`): `QEMU_AARCH64_VERIFIED smmu=pass nvme=pass omvol01=pass nic=pass xhci=pass pcie_pm=pass kms=pass rdma=pass cxl4=pass neg_ctrls=10` ([`receipts/qemu_aarch64_drv_gate.txt`](receipts/qemu_aarch64_drv_gate.txt)). |
| **Adversarial Fault Injection Gate** | **`PASS` (MacBook & Spark)** | [`src/omdrv_adv_fault.om`](src/omdrv_adv_fault.om): `ADV_FAULT_GATE PASS 17/17` (distinct refusal exit codes `21..37`, covering INV-1..9 + RDMA/KMS/PCIe-PM/CXL-HDM). |
| **Dual-Target Control-Plane & 10-Target Portable Backends** | **`PASS` (10/10 Targets + Zero-Recompile Gate)** | [`src/omdrv_emit_ctrl.om`](src/omdrv_emit_ctrl.om) (`vfio` + `baremetal`, 10/10 contracts) & [`src/omdrv_emit_portable.om`](src/omdrv_emit_portable.om): `a64macos`, `aarch64`, `arm-sve2-neon` (`77820030...`), `x86linux` (`qemu-x86_64`), `rv64` (`qemu-riscv64` + mutant `rc=1`), `wasm` (`4e91c9ea...`, live `node`), `spirv` (`f4eb75ff...`, `spirv-val`), `amd-cdna3` (`gfx942` Wave64 `spirv-val`, `gpu_silicon=NOT_RUN`), `intel-xe` & `intel-xe3` (`isa check` + zero-SWSB mutant `rc=1`, `gpu_silicon=NOT_RUN`), plus Zero-Recompile Future-Chip Gate (`rc=0`/`rc=72`). |
| **Zero-Copy Cross-Device Pipeline** | **`PASS` (Bit-Exact Parity)** | [`contracts/gb20b_nvme_nic_pipeline.omdrv`](contracts/gb20b_nvme_nic_pipeline.omdrv) (`9/9 AEGIS_PASS`) wired end-to-end (`1,522 B` pure OM-2, SHA-256 `e91f9d01...` bit-exact MacBook & Spark; 4-stage single-writer handoff + double-writer `-20`, missing-TLBI-fence `-21`, SM121 ceiling `rc=72`; [`receipts/portable_zerocopy_pipeline.txt`](receipts/portable_zerocopy_pipeline.txt)). |
| **Monk Static SM121 Gate & Tamper Controls** | **`PASS` (MacBook & Spark)** | [`src/omdrv_emit_sm121.om`](src/omdrv_emit_sm121.om): `14` SM121 kernels + `5` static hazard neg controls (`rc=101..107`); Spark `monk_check` **11/11 non-OMMA kernels PASS (`hazards=0`)** + tamper controls (`clean=0`, `1byte_tamper=12`, `stall_shave=17`; [`receipts/gb10_monk_static_gate.txt`](receipts/gb10_monk_static_gate.txt)). |
| **Turing Active vs. Random (`EXP-003` & `EXP-004`)** | **`POSITIVE_GAIN` (`EXP-004`, `n=128`)** | [`docs/TURING_PROFILE.md`](docs/TURING_PROFILE.md) (`EXP-003`, `n=16`: Active `16/16` `+18.718 bits` vs Random `14/16` `+10.624 bits`, honest `-20.28 T_ideal` since `L_M=39 > 16`); [`docs/TURING_PROFILE_EXP004.md`](docs/TURING_PROFILE_EXP004.md) (`EXP-004`, brand-new sealed `D2` `n=128`, `90127b7e...`, `test_query_history=NONE`): Active **`+78.502112 T_ideal`** (`+0.613297 T_ideal/obs`, `128/128`, `POSITIVE_GAIN`) vs Random `-0.091218 T_ideal` (`106/128`, `NEGATIVE_GAIN`); Lemma 2 memorizer `-48.0 T` & shuffled null `-350.195520 T` PASS (`<= 0 T`). |
| **Master Gate & Checksums** | **`OMEGA_DRV_MASTER_GATE PASS` (7/7)** | [`scripts/gate_all.sh`](scripts/gate_all.sh) PASS 7/7 + `shasum -a 256 -c docs/evidence/SHA256SUMS.txt` OK on MacBook & Spark ([`docs/evidence/RECEIPT.md`](docs/evidence/RECEIPT.md)). |

---

## Live 48-SM Blackwell GB10 Silicon Progression (Campaigns A–H)

All live GPU runs executed over pure-OM-2 userspace VFIO + ARM SMMUv3 (`NVIDIA_MODS=0`, `XID_DELTA=0`, `fault=0x00000000`, `DMESG_BASE=1841/1520`, [`docs/evidence/gb10_silicon_summary.txt`](docs/evidence/gb10_silicon_summary.txt)):

| Campaign | Kernel & Full Progression | Scope / Hardware Telemetry |
|---|---|---|
| **A — 1-PFLOP Sparse NVFP4** | `OMMA.SF.SP.168128` 3-arm ctrl PASS (`0x47600000`/`0xc7600000`/`0x00000000`); v1 `unroll=32` `986.724 TFLOP/s` -> v2 `unroll=64` **`991.227 TFLOP/s`** -> v3 `unroll=128` `991.201 TFLOP/s` | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `gemm_shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128`, `payload_bytes=524288`, `XID_DELTA=0` |
| **B — Dense BF16 Tensor Core** | `HMMA.16816.F32.BF16` 3-arm `0-ULP` CPU parity PASS; v1 naive **`123.778 TFLOP/s`** -> v2 L2-swizzle `123.694 TFLOP/s` (+ v3 QMD `SMEM=0` `STS`/`LDS` hazard discovered -> formalized as INV-9 & `sm121_qmd_smem_guard`) | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `gemm_shape=8192x64B_BF16_HMMA_16816_F32`, `payload_bytes=524288`, `XID_DELTA=0` |
| **C — 16 MiB LPDDR5X Stream & APU Coherence** | 2-arm coherence PASS (`0xa55a1234` / `0x5aa5edcb`); v1 `ILP=1` `219.232 GB/s` -> v2 `ILP=4` **`236.240 GB/s`** (`99.72%` of `236.9 GB/s` DRAM ceiling) -> v3 `ILP=8` `228.232 GB/s` | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=prefill`, `gemm_shape=16MiB_LDG_E_128_STREAM`, `payload_bytes=16777216`, `XID_DELTA=0` |
| **D — 1,000-Tick Reflex Loop** | Neg ctrl PASS (`idle_ack_delta=0`); 1,000-tick monotonic loop `min=3504/4816 ns`, **`p50=5808 ns`**, **`p99=6112 ns`**, `max=16048 ns`, `misses_100us=0` | `MICROKERNEL_SASS_PASS`, `XID_DELTA=0` |
| **E — Zero-`I2F` `LOP3.LUT` W4 + HMMA** | Zero-`I2F` magic-bias W4 unpack fused with `HMMA.16816` (`SMEM=0`): **`122.157 TFLOP/s`** | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=gemm`, `gemm_shape=8192x64B_W4_LOP3_HMMA_16816`, `payload_bytes=524288`, `XID_DELTA=0` |
| **F — Warp-Only Flash-Attention-2** | Fused `HMMA` + `SHFL.BFLY` softmax (`SMEM=0`, `0 BAR.SYNC`): **`51.738 TFLOP/s`** | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=attention`, `gemm_shape=48SM_384W_FA2_SHFL_BFLY`, `payload_bytes=524288`, `XID_DELTA=0` |
| **G — Persistent CTA Work-Stealing** | Monotonic work-stealing persistent CTA queue (`SMEM=0`): **`211.713 GB/s`** | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=prefill`, `gemm_shape=16MiB_PERSIST_CTA_WS`, `payload_bytes=16777216`, `XID_DELTA=0` |
| **H — Unified APU Grace + GB10 Ring** | Coherent Grace CPU <-> GB10 GPU producer-consumer ring (`SMEM=0`): **8/8 rounds, `mismatches=0`, `best_us=10 us`** | `FULL_WORKLOAD_GPU_PASS`, `workload_kind=decode`, `gemm_shape=8R_APU_COHERENT_RING`, `payload_bytes=524288`, `XID_DELTA=0` |

---

## Published `OMSC01` Proof-Carrying Papers (Zenodo)

- **Paper #580 (`omdrv_universal_algebra`):** Live on Zenodo — DOI [`10.5281/zenodo.25029583`](https://zenodo.org/records/25029583) (Concept `10.5281/zenodo.25029582`, 4-node bit-exact `OMSC01` capsule `9d3ab45a...`, `omh08_x0=0x78a09e901496752d`, 1-bit tamper `rc=61`, 25/25 Lean 4 decls).
- **Paper #581 (`omdrv_gb10_silicon_kernels`):** Live on Zenodo — DOI [`10.5281/zenodo.25029901`](https://zenodo.org/records/25029901) (Concept `10.5281/zenodo.25029900`, 4-node bit-exact `OMSC01` capsule, `omh08_x0=0x57b84166de2d7e97`, live 48-SM GB10 Campaigns A–H + `EXP-004` `+78.502112 T_ideal`).

---

## Quick Start (Pure Seeded OM-2)

```sh
# Run the complete 7-stage master verification gate
sh scripts/gate_all.sh

# Verify cryptographic evidence checksums from repo root
shasum -a 256 -c docs/evidence/SHA256SUMS.txt

# Or build & run the unified OMDRV01 compiler CLI directly
{ printf 'target a64macos\n'; cat src/omdrv_cc.om; } | ~/.local/bin/omc > build/omdrv_cc \
  && chmod +x build/omdrv_cc && codesign -s - -f build/omdrv_cc
./build/omdrv_cc selftest
./build/omdrv_cc emit-all
```

---

## License & Trade-Name Notice

Licensed under [`Apache-2.0 WITH LLVM-exception`](LICENSE) (see [`NOTICE`](NOTICE) for trade-name reservations).
