# `omega-drv` Master Verification Receipt (`OMDRV01`)

**Timestamp (UTC):** `2026-12-11T07:45:00Z` (adversarial audit remediation pass)  
**Repository:** `omega-drv` (100% Pure Seeded `OM-2`, zero C, zero `gcc`, zero Python runtime, zero `.ko` kernel modules)  
**Compilers:** MacBook Apple Silicon `~/.local/bin/omc` (`target a64macos`); DGX Spark AArch64 `~/canon/omega-mv/seed/out/omc` (`28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072`)  
**Static Hazard Audit (`omega-inspector scan --strict --json`):** `25/25` `.om` files (`21` in `src/*.om` + `4` in `qemu/*.om`) **`rc=0 CLEAN`** (`max_regs <= 14`, zero `ZEON_RETRY_TRAP` / `eager_bounds`) on both MacBook and Spark.

---

## 1. Formal Verification Gate (Lean 4 — 2026-11-28 Audit Floor)

- **Toolchain:** MacBook Lean `4.32.2` (`-DwarningAsError=true`, `MAC_EXIT=0`) and DGX Spark Lean `4.36.0` (`-DwarningAsError=true`, `SPARK_EXIT=0`).
- **Audit Counters:** `sorry_count: 0`, `native_decide_count: 0`, `warnings: 0`, `errors: 0`.
- **Axioms:** `axioms: [propext, Classical.choice, Quot.sound]` (standard core axioms only; zero custom axioms, zero `unsafe`, zero `@[implemented_by]`, zero `@[extern]`).
- **Broken-Model Negative Controls (`broken_model_controls`):** `56/56` executed and refuted across all `7` standalone Lean 4 suites (`63` public theorems + `56` broken-model negative controls = `119` `#print axioms`-audited declarations).

| Proof File | SHA-256 | Core Theorems | Broken-Model Controls | Receipts |
|---|---|---:|---:|---|
| `proofs/OmegaDrvUniversalSafety.lean` | `50491de56bae837e408450a0b2a612f28676bbeaa3335b4fbe769a06e27f6545` | `14` | `11` (`neg_ctrl_dma_uaf`, `neg_ctrl_smmu_overlap`, `neg_ctrl_cca0_wb`, `neg_ctrl_ring_overrun`, `neg_ctrl_omvol01_wrap`, `neg_ctrl_mmio_ro_write`, `neg_ctrl_cap_escalation`, `neg_ctrl_rdma_uaf`, `neg_ctrl_kms_scanout_uaf`, `neg_ctrl_pcie_d3hot_dma`, `neg_ctrl_cxl_hdm_overlap`) | `receipts/lean_universal_mac.txt`, `receipts/lean_universal_spark.txt` |
| `proofs/OmegaDrvSm121Silicon.lean` | `0e8081ba39b6218eb34102075a042786f7ad168e6d6b0682a7aa3ed78d82ee1c` | `9` | `10` (`neg_ctrl_r62_overflow`, `neg_ctrl_ldg128_unaligned`, `neg_ctrl_alu_stall4`, `neg_ctrl_hmma_16cyc`, `neg_ctrl_omma_under29`, `neg_ctrl_nested_bssy`, `neg_ctrl_smem_bank_conflict`, `neg_ctrl_qmd_smem_zero_sts`, `neg_ctrl_lop3_bias_err`, `neg_ctrl_persistent_cta_livelock`) | `receipts/lean_sm121_mac.txt`, `receipts/lean_sm121_spark.txt` |
| `proofs/OmdrvArbiterCoreVerified.lean` | `ff0bb57d8d9aa982577afb1cc5233191fe46d965e1833c5c24085440572f0681` | `7` | `3` (`neg_ctrl_p2_cannot_preempt_p0`, `neg_ctrl_unaligned_dma_refused`, `neg_ctrl_qmd_smem_zero_refused`) | `artifacts/omdrv_arbiter_lean4_axioms.txt` |
| `proofs/OmegaApplianceEnvelope.lean` | `06649a44232cb5d896b2c7b3dd7004b99b41cebf61478c1240de8936ceb6f799` | `4` | `6` (`neg_ctrl_bad_cap`, `neg_ctrl_mmio_oob`, `neg_ctrl_dma_oob`, `neg_ctrl_rmr_overlap`, `neg_ctrl_envelope_violation`, `neg_ctrl_qmd_smem0`) | `receipts/rung3_omap01_receipt.md` |
| `proofs/OmegaSiliconCoDesign.lean` | `7b0b9101cff291e3fdc5b008544d1ba870656b71cc62ffa6e429070e1a134d11` | `4` | `7` (`neg_ctrl_rtl_inv1_cap`, `neg_ctrl_rtl_inv2_mmio`, `neg_ctrl_rtl_inv3_dma`, `neg_ctrl_rtl_inv4_rmr`, `neg_ctrl_rtl_inv8_regs`, `neg_ctrl_rtl_inv8_smem`, `neg_ctrl_rtl_inv9_smem0`) | `receipts/rung4_codesign_seed_receipt.md` |
| `proofs/OmegaLeaseBroker.lean` | `c8ee637d8016588486873640535ac96bf2d568b2aaab1db12630f9d1d1673946` | `12` | `12` (`neg_ctrl_forged_token_renew`, `neg_ctrl_forged_token_release`, `neg_ctrl_expired_lease_renew`, `neg_ctrl_same_tier_overlap`, `neg_ctrl_uncached_watermark`, `neg_ctrl_cached_watermarks`, `neg_ctrl_thermal_redline`, `neg_ctrl_trip1_hw_xid_nvmod`, `neg_ctrl_trip2_doorbell_rwx`, `neg_ctrl_trip3_forged_drift`, `neg_ctrl_trip4_quorum_loss`, `neg_ctrl_trip5_thermal_vram_redline`) | `receipts/rung5_sustained_ops_receipt.md` |
| `proofs/Osc1IrHardwareEquiv.lean` | `94e34f0405e6913c25beec1cde087ffdd9aaa03a7cdcb19322eddc36b541eac4` | `13` | `7` (`neg_ctrl_wrong_solinas_eps`, `neg_ctrl_missing_canon_ge_p`, `neg_ctrl_wrong_pipeline_latency_20`, `neg_ctrl_sub_expected_const_off_by_one`, `neg_ctrl_block_a_latency_3_not_ready`, `neg_ctrl_block_a_inv9_smem0_fault29`, `neg_ctrl_block_b_loss_exceeds_max`) | `receipts/lean_osc1ir_hardware_equiv.txt` |

---

## 2. Live 48-SM Blackwell GB10 Silicon Gate (Campaigns A–H, Zero-NVIDIA VFIO v6)

- **Host:** DGX Spark (`NVIDIA GB10`, SM121, 48 SMs, 192 Tensor Cores, 384 warps, 12,288 threads, 24 MiB L2)
- **Driver Stack:** 100% pure seeded `OM-2` userspace over Linux `vfio-pci` (`000f:01:00.0`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `fault=0x00000000`, `DMESG_BASE=1841` Round 1 / `DMESG_BASE=1520` Round 2, `PID_PRE == PID_POST`)
- **Static & Monk Tamper Gate:** `src/omdrv_emit_sm121.om` (`14` kernels + `5` neg controls incl. `INV-9` `rc=107`), Spark `monk_check` `11/11` non-OMMA kernels PASS (`hazards=0`), 1-byte unsigned tamper `rc=12` (`digest-spoof`), self-signed stall-shaved mutant `rc=17` (`sm121-hazard`).

| Campaign | Kernel / Workload | Scope Verdict | Workload Metadata | Measured Result | Telemetry |
|---|---|---|---|---|---|
| **A** | `OMMA.SF.SP.168128` In-Register NVFP4 2:4 Tensor Probe | `MICROKERNEL_SASS_PASS` | `workload_kind=tensor_throughput_probe`, `payload_bytes=524288`, `shape=8192x64B_NVFP4_E2M1_OMMA_SF_SP_168128` (synthetic in-register 8,192-iter probe, not memory-backed GEMM) | 3-arm ctrl PASS (`0x47600000`/`0xc7600000`/`0x0`, sentinel `0x04f4f403`); v1 `986.724` -> v2 **`991.227 TFLOP/s`** -> v3 `991.201 TFLOP/s` | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **B** | `HMMA.16816.F32.BF16` In-Register BF16 Tensor Probe | `MICROKERNEL_SASS_PASS` | `workload_kind=tensor_throughput_probe`, `payload_bytes=524288`, `shape=8192x64B_BF16_HMMA_16816_F32` (synthetic in-register 8,192-iter probe, not memory-backed GEMM) | 3-arm `0-ULP` CPU parity PASS; v1 **`123.778 TFLOP/s`** -> v2 L2-swizzle `123.694 TFLOP/s` (+ QMD `SMEM=0` root-cause discovery -> `INV-9`) | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **C** | Coalesced `LDG.E.128` 16 MiB LPDDR5X Memory-Bandwidth Benchmark | `MICROKERNEL_SASS_PASS` | `workload_kind=stream_bw`, `payload_bytes=16777216`, `shape=16MiB_LDG_E_128_STREAM` (memory-bandwidth benchmark, not LLM prefill) | 2-arm CPU<->GPU coherence (`0xa55a1234`/`0x5aa5edcb`); v1 `ILP=1` `219.232` -> v2 `ILP=4` **`236.240 GB/s`** (`99.72%` of `236.9 GB/s` DRAM ceiling) -> v3 `ILP=8` `228.232 GB/s` | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **D** | Deterministic Reflex 1,000-Tick Loop | `MICROKERNEL_SASS_PASS` | `workload_kind=reflex_doorbell`, `payload_bytes=64` | Idle neg ctrl `idle_ack_delta=0`; `min=3504 ns` (4816 ns hot), `p50=5808 ns`, `p99=6112 ns`, `max=16048 ns`, `misses_100us=0` | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **E** | Hoisted Zero-`I2F` `LOP3.LUT` W4 Unpack + In-Register `HMMA.16816` (`SMEM=0`) | `MICROKERNEL_SASS_PASS` | `workload_kind=w4_unpack_hoisted_probe`, `payload_bytes=524288`, `shape=8192x64B_W4_LOP3_HOISTED_HMMA_16816` (W4 unpack hoisted outside 8,192-iter loop, not fused per-iteration W4 GEMM) | **`122.157 TFLOP/s`** | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **F** | Static-Register `4x HMMA` + `5x SHFL.BFLY`/`FADD` Micro-Loop (`SMEM=0`, `0 BAR`) | `MICROKERNEL_SASS_PASS` | `workload_kind=hmma_shfl_micro_loop`, `payload_bytes=524288`, `shape=48SM_384W_HMMA_SHFL_BFLY_MICRO` (no `Q@K^T`, no softmax/`exp2`, no `P@V`, no loop loads — not Flash-Attention-2) | **`51.738 TFLOP/s`** | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **G** | Fixed-Count Strided `LDG.E.128` + `LOP3` XOR Bandwidth Probe (`SMEM=0`) | `MICROKERNEL_SASS_PASS` | `workload_kind=strided_stream_bw`, `payload_bytes=16777216`, `shape=16MiB_STRIDED_LDG_XOR` (no atomic work-stealing queue, not LLM prefill) | **`211.713 GB/s`** | `XID_DELTA=0`, `NVIDIA_MODS=0` |
| **H** | Unified APU Grace CPU + GB10 Coherent Ring Probe (`SMEM=0`) | `MICROKERNEL_SASS_PASS` | `workload_kind=apu_coherent_ring_probe`, `payload_bytes=524288`, `shape=8R_APU_COHERENT_RING_PROBE` (delegates to Campaign G strided `LDG.E.128` + `LOP3` XOR probe, not LLM decode) | **`8/8` coherent rounds**, `mismatches=0`, `best_us=10 us` | `XID_DELTA=0`, `NVIDIA_MODS=0` |

---

## 3. Turing-Gain Active vs. Random Experiment Selection (`EXP-003` & `EXP-004`)

- **Scorer:** Pure seeded `OM-2` `turing_score.om` (`SELF_TEST PASS 7/7` bit-exact on MacBook & Spark; integer micro-bits `1 bit = 1,000,000 ub`, Q16 KT add-1/2 smoothing).
- **`EXP-003` (`docs/TURING_PROFILE.md`, `n=16`, sealed `D` SHA-256 `e4968827...`, `test_query_history=NONE`):** Active `16/16` (`100%`, `+18.718 bits` data savings, `-20.281912 T_ideal` due to `L_M=39 > 16`) vs Random `14/16` (`87.5%`, `+10.624 bits`, `-19.376156 T_ideal`); Lemma 2 memorizer `-48.0 T` & shuffled null `-76.149440 T` PASS `<= 0 T`.
- **`EXP-004` (`docs/TURING_PROFILE_EXP004.md`, `n=128`, sealed `D2` SHA-256 `90127b7e...`, `test_query_history=NONE`, bit-exact `6b8c9773...`):**
  - **Arm A (Omega Active Selector, `B_q=12`, `L_M=53` incl. `INV-9`):** `128/128` (`100%`, `fp=0, fn=0`) -> **`T_ideal = +78.502112 T_ideal`** (`+0.613297 T_ideal/obs`, `T_vs_uniform = +59.227161 T_ideal`, `POSITIVE_GAIN`).
  - **Arm B (Random Chooser, `seed=0x20261214`, `L_M=33`):** `106/128` (`82.8%`, `fp=22`) -> **`T_ideal = -0.091218 T_ideal`** (`-0.000712 T_ideal/obs`, `NEGATIVE_GAIN`).
  - **Active Advantage:** **`+78.593330 T_ideal`** (`+0.614009 T_ideal/obs`).
  - **Mandatory Negative Controls:** Lemma 2 memorizer **`-48.000000 T_ideal`** (`<= 0` PASS); shuffled-label null **`-350.195520 T_ideal`** (`<= 0` PASS).

---

## 4. Universal Driver Engine, QEMU AArch64, 10-Target Portable & 17-Mutant Adversarial Gate

- **17-Mutant Adversarial Fault-Injection Gate (`src/omdrv_adv_fault.om`):** `ADV_FAULT_GATE PASS 17/17` with 17 distinct non-zero exit codes (`rc 21..37`) covering DMA UAF, SMMU overlap, `CCA=0` WB, `LDG.E.128` alignment, `R62/R63` overflow, ALU 2-cycle WAR shave, HMMA 16-cycle RAW shave, NVMe `OMVOL01` RO + `u64` wrap, ring wrap overrun, RO MMIO write, capability escalation, 1-bit `OMDRV01` cert tamper + over-limit `future-chip-2035`, `INV-9` QMD `SMEM=0` `STS`/`LDS`, RDMA RKey UAF, KMS scanout UAF, PCIe D3hot active-DMA, and CXL 4.0 HDM overlap (verified on MacBook & Spark).
- **`OMDRV01` Core Tools:** `omdrv_schema` (`4/4`), `omdrv_aegis_check` (`11/11`, `INV-1..9`), `omdrv_cc` (`4/4`, `emit-all` `14/14` bit-exact SHA-256 `3cda04ec907125696549dcea4721dbc1ef1d3058fbd23ceafc4a6166482f3ba2` across MacBook & Spark); live Spark ACPI IORT & PCIe discovery (`receipts/spark_live_discovery.txt`, `IORT len=3904 rev=6 nodes=68`, 4 live PCIe EPs).
- **QEMU AArch64 Bare-Metal Gate (`receipts/qemu_aarch64_drv_gate.txt`):** `build/OMDRV_QEMU.EFI` (`158,720`-byte PE32+, SHA-256 `1aeda1c6...`) live-booted under `qemu-system-aarch64 -machine virt,iommu=smmuv3` with `-device nvme -device e1000e -device qemu-xhci -device ramfb` -> `QEMU_AARCH64_VERIFIED smmu=pass nvme=pass omvol01=pass nic=pass xhci=pass pcie_pm=pass kms=pass rdma=pass cxl4=pass neg_ctrls=10`.
- **10-Target Multi-Vendor + Zero-Recompile Future-Chip + Zero-Copy Pipeline (`receipts/portable_*.txt`):** `a64macos` (`HOST-VERIFIED`), `aarch64` (`HOST-VERIFIED`), `x86linux` (`qemu-x86_64`), `rv64` (308-byte `EM_RISCV=243` + `SLTU` 1-bit mutant `rc=1`), `wasm` (`4e91c9ea...`, live `node` MacBook+Spark), `spirv` (`f4eb75ff...`, `spirv-val` Vulkan 1.3), `intel-xe` / `intel-xe3` (`isa check` + zero-SWSB mutant `rc=1`, `gpu_silicon=NOT_RUN`), `amd-cdna3` (`e675bd5f...`, `spirv-val`, `gpu_silicon=NOT_RUN`), `arm-sve2-neon` (`77820030...`, `HOST-VERIFIED`), Zero-Recompile Future-Chip (`future-chip-2035-ext` rc=0 valid / rc=72 over-limit; `28` chips in `tables/chips.tsv` incl. `b200-sxm`), and Zero-Copy Cross-Device Pipeline (`e91f9d01...`, bit-exact MacBook & Spark).

---

## 5. Wave 4 Loop 5 — OSC1IR-to-RTL Template Pipeline, Yosys `$equiv`, CMOS Liberty & ECP5-85F (Honest Scope)

- **Static Verified-Hash RTL Template Emitter (`src/osc1ir_to_rtl.om`):** Validates binary `OSC1IR` header magic and FNV-1a-64 digest, then emits fixed pipelined Verilog RTL templates for Blocks A, B, and C (NOT a general arbitrary-IR-to-RTL high-level synthesizer).
- **Block A (`rtl/om_block_a_aegis.v`, 4-cycle fixed latency):** 6-invariant (`INV-1,2,3,4,8,9`) `< 4 GiB` DMA/MMIO hardware check template (omitting `INV-5,6,7`).
- **Yosys `$equiv` (`4,078/4,078` cells):** Behavioral RTL vs `techmap`+`abc` on Blocks A, B, and `om_mul16x16_pipe`; `techmap`-only with `om_mul16x16_pipe` blackboxed on Block C top.
- **CMOS Liberty (`receipts/yosys_cmos_liberty_report.txt`):** Uses Yosys's generic 5-cell textbook CMOS library (`BUF`, `NOT`, `NAND`, `NOR`, `DFF`), not a foundry PDK sign-off netlist.
- **ECP5-85F (`LFE5U-85F-8`, `receipts/ecp5_block_*.log`):** Standalone unconstrained P&R per block (`223.46 MHz` A, `215.89 MHz` B, `200.52 MHz` C); combined standalone IOs (`683 > 365`) exceed a single ECP5-85F package, and Block C exhibits `-2.14 ns` async-reset (`rst_n` -> `res_o`) slack.
- **Real Bug Caught by Lean 4 (`proofs/Osc1IrHardwareEquiv.lean`):** Proved concrete 4-stage RTL pipeline equivalence for Blocks A and B (`block_a_fixed_latency_4_equiv`, `block_b_fixed_latency_4_equiv`, replacing the removed vacuous 1-cycle theorem), 21-cycle stream equivalence for Block C, and caught the real off-by-1 constant bug in `src/goldilocks_alu_core.om:84` (`0xfffffffefffffffb` vs `(3 - 10) mod p = 0xfffffffefffffffa`, returning `rc=2`).
