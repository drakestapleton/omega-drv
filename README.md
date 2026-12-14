# `omega-drv` — Sealed Bare-Metal Silicon Appliance Engine (`OMDRV01`)

**Loop 4 — Sealed Single-Purpose Silicon Appliances:** `omega-drv` is the pure seeded Omega (`OM-2`) driver-kernel engine for whole-boot, zero-OS, zero-C bare-metal EFI (`OMDRV_QEMU.EFI`, `OMAP02_UNIKERNEL.EFI`) and userspace-VFIO silicon appliances. Instead of layering an AI runtime on top of a general-purpose Linux kernel, C `.ko` modules, `libc`, and an interactive shell, `omega-drv` compiles declarative `.omdrv` hardware contracts directly into sealed single-purpose silicon control planes where no shell, no `libc`, no `.ko` module, and no unverified syscall surface exists to exploit.

Think of `omega-drv` as a **flight-envelope computer for an AlphaZero-style deterministic self-play habitat on bare silicon**: agents and compilers express hardware intent for GPUs, NVMe drives, 10GbE NICs, USB controllers, RDMA queue pairs, display KMS scanout, or future CXL fabrics in plain-text `.omdrv` contracts, and the `OM-2` engine proves all 9 hardware safety invariants before a single byte touches MMIO or DMA—with **zero C, zero `gcc`, zero Python, and zero `.ko` kernel modules**.

For example, onboarding a new CXL 4.0 NPU takes **one tab-separated row** in [`tables/devices.tsv`](tables/devices.tsv) and one 20-line contract in [`contracts/future_cxl4_npu_2035.omdrv`](contracts/future_cxl4_npu_2035.omdrv)—no compiler rebuild required. On NVIDIA DGX Spark (Blackwell GB10 / SM121), the same zero-CUDA, zero-`.ko` engine drives all 48 SMs (384 warps) in live `MICROKERNEL_SASS_PASS` silicon probes up to **`991.227 TFLOP/s`** (in-register 8,192-iteration `OMMA.SF.SP.168128` NVFP4 2:4 throughput probe, not memory-backed GEMM) and **`236.240 GB/s`** (`16 MiB` LPDDR5X `stream_bw` memory-bandwidth benchmark, `99.72%` of measured DRAM read ceiling, not LLM prefill) with `XID_DELTA=0` and `NVIDIA_MODS=0`.

### Non-Negotiable Epistemic Floor

Every claim, kernel, and contract in `omega-drv` is gated fail-closed:
- **Lean 4:** `7` standalone Lean 4 suites (`sorry_count: 0`, `native_decide_count: 0`, `-DwarningAsError=true`, `axioms: [propext, Classical.choice, Quot.sound]`, zero custom axioms) verified on BOTH MacBook Lean `4.32.2` and DGX Spark Lean `4.36.0`, plus mandatory load-bearing `broken_model_controls` refuted across every suite.
- **Mutation & Tamper Kills:** Adversarial fault injection (`17/17` distinct refusal codes), 1-byte tamper (`rc=12`), and stall-shave (`rc=17`) controls must fail closed.
- **Deterministic Hardware Parity:** Multi-node bit-exact parity across Apple Silicon and DGX Spark, `XID_DELTA=0` on live GB10 silicon, and strict `MICROKERNEL_SASS_PASS` scope labeling (zero conflation of synthetic micro-loops or bandwidth probes with full GEMM/Flash-Attention/LLM workloads).
- **Explicit Hardware Boundaries:** Unexecuted external GPU targets (`amd-cdna3`, `intel-xe`, `intel-xe3`) are explicitly labeled unexecuted on physical vendor silicon (`OPEN` / `NOT_QUALIFIED`; see Verified Status Matrix below).

---

## Architecture at a Glance

```text
tables/chips.tsv (28 chips)  +  tables/devices.tsv (18 devices)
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
& PCIe Discovery   9 Subsystems +      (7 Suites, Mac     MICROKERNEL_SASS_PASS
(Read-Only)        10 Neg Controls     4.32.2 + Spark     Campaigns A–H
                                       4.36.0)            (XID_DELTA=0)
```

---

## Verified Status Matrix

| Subsystem | Scope / Verdict | Evidence & Key Metrics |
|---|---|---|
| **Zero-Recompile Hardware Tables** | **`PASS` (MacBook & Spark)** | [`tables/chips.tsv`](tables/chips.tsv) (`28` chips, incl. `b200-sxm`, corrected GB10 `l2_kb=24576`, `spark-ring` `l2_kb=49152`), [`tables/devices.tsv`](tables/devices.tsv) (`18` cols, `18` devices). |
| **Pure-OM-2 `OMDRV01` Verifier & CLI (INV-1..9)** | **`PASS` (Bit-Exact Parity)** | [`src/omdrv_discover.om`](src/omdrv_discover.om), [`src/omdrv_schema.om`](src/omdrv_schema.om) (`4/4`), [`src/omdrv_aegis_check.om`](src/omdrv_aegis_check.om) (`11/11` incl. NIST SHA-256 & INV-1..9 neg controls including real-silicon `QMD SMEM=0` guard), [`src/omdrv_cc.om`](src/omdrv_cc.om) (`4/4`, `emit-all 14/14` SHA-256 `3cda04ec...` identical on MacBook & Spark). All `25/25` `.om` files (`21` in `src/*.om` + `4` in `qemu/*.om`) pass `omega-inspector scan --strict --json` (`rc=0 CLEAN`, `max_regs <= 14`). |
| **Live Spark Read-Only Discovery** | **`PASS` (DGX Spark)** | [`receipts/spark_live_discovery.txt`](receipts/spark_live_discovery.txt): `IORT len=3904 rev=6 nodes=68`, `RMR idx=50 remap_permitted=1`, 4 live PCIe EPs (`144d:a810`, `10ec:8127`, `14c3:7925`, `10de:2e12`), Group 20 reserved regions. |
| **Lean 4 Formal Safety Proofs (7 Suites)** | **`PASS` (MacBook 4.32.2 & Spark 4.36.0)** | [`proofs/OmegaDrvUniversalSafety.lean`](proofs/OmegaDrvUniversalSafety.lean) (`14` thms + `11` `neg_ctrl_*`), [`proofs/OmegaDrvSm121Silicon.lean`](proofs/OmegaDrvSm121Silicon.lean) (`9` thms + `10` `neg_ctrl_*`), [`proofs/OmdrvArbiterCoreVerified.lean`](proofs/OmdrvArbiterCoreVerified.lean) (`7` thms + `3` `neg_ctrl_*`), [`proofs/OmegaApplianceEnvelope.lean`](proofs/OmegaApplianceEnvelope.lean) (`4` thms + `6` `neg_ctrl_*`), [`proofs/OmegaSiliconCoDesign.lean`](proofs/OmegaSiliconCoDesign.lean) (`4` thms + `7` `neg_ctrl_*`), [`proofs/OmegaLeaseBroker.lean`](proofs/OmegaLeaseBroker.lean) (`12` thms + `12` `neg_ctrl_*`), and [`proofs/Osc1IrHardwareEquiv.lean`](proofs/Osc1IrHardwareEquiv.lean) (`13` thms + `7` `neg_ctrl_*`): **`63` theorems + `56` `broken_model_controls` refuted**, `-DwarningAsError=true`, `sorry_count: 0`, `native_decide_count: 0`, `axioms: [propext, Classical.choice, Quot.sound]`. |
| **QEMU AArch64 Live Driver Gate** | **`PASS` (Spark QEMU)** | [`qemu/omdrv_qemu_efi.om`](qemu/omdrv_qemu_efi.om) (`158,720 B` `OMDRV_QEMU.EFI`): `QEMU_AARCH64_VERIFIED smmu=pass nvme=pass omvol01=pass nic=pass xhci=pass pcie_pm=pass kms=pass rdma=pass cxl4=pass neg_ctrls=10` ([`receipts/qemu_aarch64_drv_gate.txt`](receipts/qemu_aarch64_drv_gate.txt)). |
| **Adversarial Fault Injection Gate** | **`PASS` (MacBook & Spark)** | [`src/omdrv_adv_fault.om`](src/omdrv_adv_fault.om): `ADV_FAULT_GATE PASS 17/17` (distinct refusal exit codes `21..37`, covering INV-1..9 + RDMA/KMS/PCIe-PM/CXL-HDM). |
| **Dual-Target Control-Plane & 10-Target Portable Backends** | **`PASS` (10/10 Targets + Zero-Recompile Gate)** | [`src/omdrv_emit_ctrl.om`](src/omdrv_emit_ctrl.om) (`vfio` + `baremetal`, 10/10 contracts) & [`src/omdrv_emit_portable.om`](src/omdrv_emit_portable.om): `a64macos`, `aarch64`, `arm-sve2-neon` (`77820030...`), `x86linux` (`qemu-x86_64`), `rv64` (`qemu-riscv64` + mutant `rc=1`), `wasm` (`4e91c9ea...`, live `node`), `spirv` (`f4eb75ff...`, `spirv-val`), `amd-cdna3` (`gfx942` Wave64 `spirv-val`, `gpu_silicon=NOT_RUN`), `intel-xe` & `intel-xe3` (`isa check` + zero-SWSB mutant `rc=1`, `gpu_silicon=NOT_RUN`), plus Zero-Recompile Future-Chip Gate (`rc=0`/`rc=72`). |
| **Zero-Copy Cross-Device Pipeline** | **`PASS` (Bit-Exact Parity)** | [`contracts/gb20b_nvme_nic_pipeline.omdrv`](contracts/gb20b_nvme_nic_pipeline.omdrv) (`9/9 AEGIS_PASS`) wired end-to-end (`1,522 B` pure OM-2, SHA-256 `e91f9d01...` bit-exact MacBook & Spark; 4-stage single-writer handoff + double-writer `-20`, missing-TLBI-fence `-21`, SM121 ceiling `rc=72`; [`receipts/portable_zerocopy_pipeline.txt`](receipts/portable_zerocopy_pipeline.txt)). |
| **Monk Static SM121 Gate & Tamper Controls** | **`PASS` (MacBook & Spark, Static CPU-Only)** | [`src/omdrv_emit_sm121.om`](src/omdrv_emit_sm121.om): `14` SM121 kernels + `5` static hazard neg controls (`rc=101..107`); Spark `monk_check` **11/11 non-OMMA kernels PASS (`hazards=0`)** + tamper controls (`clean=0`, `1byte_tamper=12`, `stall_shave=17`; [`receipts/gb10_monk_static_gate.txt`](receipts/gb10_monk_static_gate.txt)). |
| **Turing Active vs. Random (`EXP-003` & `EXP-004`)** | **`POSITIVE_GAIN` (`EXP-004`, `n=128`)** | [`docs/TURING_PROFILE.md`](docs/TURING_PROFILE.md) (`EXP-003`, `n=16`: Active `16/16` `+18.718 bits` vs Random `14/16` `+10.624 bits`, honest `-20.28 T_ideal` since `L_M=39 > 16`); [`docs/TURING_PROFILE_EXP004.md`](docs/TURING_PROFILE_EXP004.md) (`EXP-004`, brand-new sealed `D2` `n=128`, `90127b7e...`, `test_query_history=NONE`): Active **`+78.502112 T_ideal`** (`+0.613297 T_ideal/obs`, `128/128`, `POSITIVE_GAIN`) vs Random `-0.091218 T_ideal` (`106/128`, `NEGATIVE_GAIN`); Lemma 2 memorizer `-48.0 T` & shuffled null `-350.195520 T` PASS (`<= 0 T`). |
| **Master Gate & Checksums** | **`OMEGA_DRV_MASTER_GATE PASS` (7/7)** | [`scripts/gate_all.sh`](scripts/gate_all.sh) PASS 7/7 + `shasum -a 256 -c docs/evidence/SHA256SUMS.txt` OK on MacBook & Spark ([`docs/evidence/RECEIPT.md`](docs/evidence/RECEIPT.md)). |

---

## Live 48-SM Blackwell GB10 Silicon Progression (Campaigns A–H — `MICROKERNEL_SASS_PASS`)

All live GPU runs executed over pure-OM-2 userspace VFIO + ARM SMMUv3 (`NVIDIA_MODS=0`, `XID_DELTA=0`, `fault=0x00000000`, `DMESG_BASE=1841/1520`, [`docs/evidence/gb10_silicon_summary.txt`](docs/evidence/gb10_silicon_summary.txt)). Every campaign below is strictly scoped as **`MICROKERNEL_SASS_PASS`** — synthetic in-register tensor-core throughput probes, memory-bandwidth benchmarks, or reflex/coherence micro-kernels (NOT full end-to-end memory-backed GEMM, Flash-Attention-2, or LLM prefill/decode workloads):

| Campaign | Kernel & Exact Measurement Scope | Scope / Hardware Telemetry |
|---|---|---|
| **A — In-Register NVFP4 2:4 Tensor Probe (`emit_omma_kernel`)** | Synthetic in-register 8,192-iter `OMMA.SF.SP.168128` throughput probe (not memory-backed GEMM); 3-arm ctrl PASS (`0x47600000`/`0xc7600000`/`0x00000000`); v1 `unroll=32` `986.724 TFLOP/s` -> v2 `unroll=64` **`991.227 TFLOP/s`** -> v3 `unroll=128` `991.201 TFLOP/s` | `MICROKERNEL_SASS_PASS`, `workload_kind=tensor_throughput_probe`, `payload_bytes=524288`, `XID_DELTA=0` |
| **B — In-Register BF16 Tensor Probe (`emit_hmma_kernel`)** | Synthetic in-register 8,192-iter `HMMA.16816.F32.BF16` throughput probe (not memory-backed GEMM); 3-arm `0-ULP` CPU parity PASS; v1 naive **`123.778 TFLOP/s`** -> v2 L2-swizzle `123.694 TFLOP/s` (+ v3 QMD `SMEM=0` `STS`/`LDS` hazard discovered -> formalized as INV-9 & `sm121_qmd_smem_guard`) | `MICROKERNEL_SASS_PASS`, `workload_kind=tensor_throughput_probe`, `payload_bytes=524288`, `XID_DELTA=0` |
| **C — 16 MiB LPDDR5X Memory-Bandwidth Benchmark (`emit_stream_kernel`)** | Coalesced 16 MiB LPDDR5X streaming read benchmark (not LLM prefill) + 2-arm APU coherence PASS (`0xa55a1234` / `0x5aa5edcb`); v1 `ILP=1` `219.232 GB/s` -> v2 `ILP=4` **`236.240 GB/s`** (`99.72%` of `236.9 GB/s` DRAM ceiling) -> v3 `ILP=8` `228.232 GB/s` | `MICROKERNEL_SASS_PASS`, `workload_kind=stream_bw`, `payload_bytes=16777216`, `XID_DELTA=0` |
| **D — 1,000-Tick Reflex Loop** | Neg ctrl PASS (`idle_ack_delta=0`); 1,000-tick monotonic doorbell loop `min=3504/4816 ns`, **`p50=5808 ns`**, **`p99=6112 ns`**, `max=16048 ns`, `misses_100us=0` | `MICROKERNEL_SASS_PASS`, `workload_kind=reflex_doorbell`, `payload_bytes=64`, `XID_DELTA=0` |
| **E — Hoisted W4 `LOP3.LUT` Unpack + `HMMA` Probe (`emit_w4_lop3_hmma_kernel`)** | Zero-`I2F` magic-bias W4 `LOP3.LUT` unpack **hoisted outside** the 8,192-iteration `HMMA.16816` loop (`SMEM=0`; NOT fused per-iteration W4 GEMM): **`122.157 TFLOP/s`** | `MICROKERNEL_SASS_PASS`, `workload_kind=w4_unpack_hoisted_probe`, `payload_bytes=524288`, `XID_DELTA=0` |
| **F — Static-Register `HMMA` + `SHFL.BFLY` Micro-Loop (`emit_fa2_warp_kernel`)** | 4 static-register `HMMA` + 5 `SHFL.BFLY`/`FADD` micro-loop (`SMEM=0`, `0 BAR.SYNC`; no `Q@K^T`, no softmax/`exp2`, no `P@V`, no loop loads — NOT Flash-Attention-2): **`51.738 TFLOP/s`** | `MICROKERNEL_SASS_PASS`, `workload_kind=hmma_shfl_micro_loop`, `payload_bytes=524288`, `XID_DELTA=0` |
| **G — Strided `LDG.E.128` + `LOP3` XOR Bandwidth Probe (`emit_persist_cta_kernel`)** | Fixed-count strided `LDG.E.128` + `LOP3` XOR bandwidth probe (`SMEM=0`; no atomic work-stealing queue, not LLM prefill): **`211.713 GB/s`** | `MICROKERNEL_SASS_PASS`, `workload_kind=strided_stream_bw`, `payload_bytes=16777216`, `XID_DELTA=0` |
| **H — Unified APU Grace + GB10 Coherent Ring Probe (`emit_apu_ring_kernel`)** | Delegates GPU execution to Campaign G strided `LDG.E.128` + `LOP3` XOR probe across 8 coherent CPU<->GPU rounds (`SMEM=0`; not LLM decode): **8/8 rounds, `mismatches=0`, `best_us=10 us`** | `MICROKERNEL_SASS_PASS`, `workload_kind=apu_coherent_ring_probe`, `payload_bytes=524288`, `XID_DELTA=0` |

---

## Wave 4 Loop 5 — OSC1IR-to-RTL Template Pipeline, Yosys `$equiv`, ECP5-85F & Lean 4

Loop 5 lowers three verified OSC1IR artifacts to pipelined Verilog RTL, verifies gate-level equivalence in Yosys, runs standalone Lattice ECP5-85F P&R, and machine-checks arithmetic & pipeline equivalence in Lean 4. Every scope boundary is documented explicitly:

- **Static Verified-Hash RTL Template Emitter (`src/osc1ir_to_rtl.om`):** Validates the binary `OSC1IR` header magic and FNV-1a-64 digest, then emits fixed pipelined Verilog RTL templates for Blocks A, B, and C. It is a **static verified-hash template emitter**, NOT a general arbitrary-IR-to-RTL high-level synthesizer.
- **Block A (`rtl/om_block_a_aegis.v`, 4-cycle fixed latency):** A **6-invariant (`INV-1, 2, 3, 4, 8, 9`) `< 4 GiB` DMA/MMIO hardware check template** (enforces `dma_iova < 2^32` and `dma_iova + dma_len < 2^32`; omits `INV-5, 6, 7`).
- **Block B (`rtl/om_block_b_exit_pool.v`, 4-cycle fixed latency):** Pipelined `exit_pool_core` `pc_cost` + `pc_admit` filter.
- **Block C (`rtl/om_block_c_goldilocks_alu.v`, 21-cycle fixed latency):** Pipelined Goldilocks $F_p$ ($p = 2^{64} - 2^{32} + 1$) add/sub/mul ALU using 16 parallel 5-stage `om_mul16x16_pipe` radix-16 multipliers and Solinas reduction.
- **Yosys Formal `$equiv` (`4,078/4,078` cells proven):**
  - Blocks A (`receipts/yosys_equiv_block_a.log`), B (`receipts/yosys_equiv_block_b.log`), and `om_mul16x16_pipe` (`receipts/yosys_equiv_block_c_mul16.log`): behavioral RTL proven equivalent to `techmap` + `abc` gate netlists.
  - Block C top (`receipts/yosys_equiv_block_c.log`): behavioral RTL proven equivalent to `techmap` only, with `om_mul16x16_pipe` blackboxed.
- **CMOS Liberty Gate Report (`receipts/yosys_cmos_liberty_report.txt`):** Flattened gate area/counts use Yosys's generic 5-cell textbook CMOS library (`BUF`, `NOT`, `NAND`, `NOR`, `DFF`), not a foundry PDK sign-off netlist.
- **Lattice ECP5-85F (`LFE5U-85F-8`) P&R (`receipts/ecp5_block_*.log`):** Reported `200+ MHz` clock frequencies (`223.46 MHz` Block A, `215.89 MHz` Block B, `200.52 MHz` Block C) are **standalone unconstrained P&R per block** on the `-8` speed grade (`0` pin constraints). Combined parallel port IOs across all three standalone modules (`286 + 199 + 198 = 683 > 365` package IOs) exceed a single ECP5-85F package without a shared bus wrapper, and Block C shows `-2.14 ns` async-reset (`rst_n` -> `res_o` LSR) cross-domain slack (`7.14 ns` vs `5.0 ns` period).
- **Lean 4 Formal Proof & Real Bug Catch (`proofs/Osc1IrHardwareEquiv.lean`, `receipts/lean_osc1ir_hardware_equiv.txt`):** Verified on both MacBook Lean `4.32.2` and Spark Lean `4.36.0` (`-DwarningAsError=true`, `13` public theorems + `7` broken-model negative controls = `20` declarations, standard axioms only), including concrete 4-stage clocked RTL pipeline equivalence for Blocks A and B (`block_a_fixed_latency_4_equiv`, `block_b_fixed_latency_4_equiv`) and 21-cycle stream equivalence for Block C (`block_c_fixed_latency_21_stream_equiv`). Notably, Lean 4 caught a **real off-by-1 constant bug in `src/goldilocks_alu_core.om:84`**, where `main` compares `(3 - 10) mod p = 0xfffffffefffffffa` ($p - 7$) against `0xfffffffefffffffb` ($p - 6$), returning exit code `2` — formally proved in `osc1ir_main_catches_sub_const_off_by_one` and `neg_ctrl_sub_expected_const_off_by_one`.

---

## Published `OMSC01` Proof-Carrying Papers (Zenodo)

- **Paper #580 (`omdrv_universal_algebra`):** Live on Zenodo — DOI [`10.5281/zenodo.25029583`](https://zenodo.org/records/25029583) (Concept `10.5281/zenodo.25029582`, 4-node bit-exact `OMSC01` capsule `9d3ab45a...`, `omh08_x0=0x78a09e901496752d`, 1-bit tamper `rc=61`, 25/25 Lean 4 decls).
- **Paper #581 (`omdrv_gb10_silicon_kernels`):** Live on Zenodo — DOI [`10.5281/zenodo.25029901`](https://zenodo.org/records/25029901) (Concept `10.5281/zenodo.25029900`, 4-node bit-exact `OMSC01` capsule, `omh08_x0=0x57b84166de2d7e97`, live 48-SM GB10 `MICROKERNEL_SASS_PASS` `XID_DELTA=0` Campaigns A–H + `EXP-004` `+78.502112 T_ideal`).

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
