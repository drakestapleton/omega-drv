# `omega-drv` — Universal Proof-Carrying Driver-Kernel Engine (`OMDRV01`)

**What this unlocks for you:** Writing a hardware driver usually means fighting tens of thousands of lines of brittle C kernel modules (`.ko`) where a single misaligned register write, stale DMA address, or unguarded PCIe reset crashes the entire machine. Think of `omega-drv` like a **flight-envelope computer for bare-metal silicon**: you describe any GPU, NVMe drive, 10GbE NIC, USB controller, or future 2035 CXL fabric in a short, plain-text `.omdrv` contract, and a single 100% pure seeded Omega (`OM-2`) engine mathematically proves all 8 hardware safety invariants before a single byte touches MMIO or DMA—with **zero C, zero `gcc`, zero Python, and zero `.ko` kernel modules**.

For example, adding a brand-new 2035 CXL 4.0 NPU takes **one tab-separated row** in [`tables/devices.tsv`](tables/devices.tsv) and one 20-line contract in [`contracts/future_cxl4_npu_2035.omdrv`](contracts/future_cxl4_npu_2035.omdrv)—no compiler rebuild required.

---

## Architecture at a Glance

```text
tables/chips.tsv (27 chips)  +  tables/devices.tsv (18 devices)
                         │
                         ▼
        contracts/*.omdrv (Declarative OMDRV01 Contracts)
                         │
                         ▼
   src/omdrv_schema.om ──► src/omdrv_aegis_check.om (INV-1..8 + SHA-256)
                         │
                         ▼
           src/omdrv_cc.om (Unified Proof-Carrying CLI)
      ┌──────────────────┼──────────────────┬──────────────────┐
      ▼                  ▼                  ▼                  ▼
 Live Spark IORT    QEMU AArch64       Lean 4 Proofs     48-SM GB10
 & PCIe Discovery   SMMUv3/NVMe/NIC    (16 thms + 14     Blackwell SM121
 (Read-Only)        /xHCI Live Gate    neg controls)     Kernels (Wave 3)
```

---

## Verified Status Matrix

| Subsystem | Scope / Verdict | Evidence & Key Metrics |
|---|---|---|
| **Zero-Recompile Hardware Tables** | **`PASS` (MacBook & Spark)** | [`tables/chips.tsv`](tables/chips.tsv) (`27` chips, corrected GB10 `l2_kb=24576`, `spark-ring` `l2_kb=49152`), [`tables/devices.tsv`](tables/devices.tsv) (`18` cols, `18` devices). |
| **Pure-OM-2 `OMDRV01` Verifier & CLI (INV-1..9)** | **`PASS` (Bit-Exact Parity)** | [`src/omdrv_discover.om`](src/omdrv_discover.om), [`src/omdrv_schema.om`](src/omdrv_schema.om) (`4/4`), [`src/omdrv_aegis_check.om`](src/omdrv_aegis_check.om) (`11/11` incl. NIST SHA-256 & INV-1..9 neg controls including real-silicon `QMD SMEM=0` guard), [`src/omdrv_cc.om`](src/omdrv_cc.om) (`4/4`, `emit-all 14/14` SHA-256 `3cda04ec...` identical on MacBook & Spark). All `omega-inspector scan --strict --json` `rc=0 CLEAN`. |
| **Live Spark Read-Only Discovery** | **`PASS` (DGX Spark)** | [`receipts/spark_live_discovery.txt`](receipts/spark_live_discovery.txt): `IORT len=3904 rev=6 nodes=68`, `RMR idx=50 remap_permitted=1`, 4 live PCIe EPs (`144d:a810`, `10ec:8127`, `14c3:7925`, `10de:2e12`), Group 20 reserved regions. |
| **Lean 4 Formal Safety Proofs** | **`PASS` (MacBook 4.32.2 & Spark 4.36.0)** | [`proofs/OmegaDrvUniversalSafety.lean`](proofs/OmegaDrvUniversalSafety.lean) (`10` theorems + `7` `neg_ctrl_*`) & [`proofs/OmegaDrvSm121Silicon.lean`](proofs/OmegaDrvSm121Silicon.lean) (`7` theorems + `8` `neg_ctrl_*`, incl. real-silicon `sm121_qmd_smem_guard` & `neg_ctrl_qmd_smem_zero_sts`): `-DwarningAsError=true`, `0 sorry`, `0 native_decide`, standard core axioms only. |
| **QEMU AArch64 Live Driver Gate** | **`PASS` (Spark QEMU)** | [`qemu/omdrv_qemu_efi.om`](qemu/omdrv_qemu_efi.om) (`155,648 B` `OMDRV_QEMU.EFI`): `QEMU_AARCH64_VERIFIED smmu=pass nvme=pass omvol01=pass nic=pass xhci=pass neg_ctrls=4` ([`receipts/qemu_aarch64_drv_gate.txt`](receipts/qemu_aarch64_drv_gate.txt)). |
| **Adversarial Fault Injection Gate** | **`PASS` (MacBook & Spark)** | [`src/omdrv_adv_fault.om`](src/omdrv_adv_fault.om): `ADV_FAULT_GATE PASS 17/17` (distinct refusal exit codes `21..37`, covering INV-1..9 + RDMA/KMS/PCIe-PM/CXL-HDM). |
| **Turing Measurement (`EXP-003` & `EXP-004`)** | **`EXP-003 AUDITED` / `EXP-004 PREREGISTERED`** | [`docs/TURING_PROFILE.md`](docs/TURING_PROFILE.md) (`EXP-003`, `n=16`: Active `16/16` `+18.718 bits` vs Random `14/16` `+10.624 bits`, honest negative net `-20.28 T_ideal` since `L_M=39 > 16`; Lemma 2 memorizer `-48.0 T`, shuffled null `-76.15 T`; [`receipts/gb10_turing_exp003.txt`](receipts/gb10_turing_exp003.txt)); [`docs/TURING_PROFILE_EXP004.md`](docs/TURING_PROFILE_EXP004.md) preregistered for brand-new sealed `D2` (`n=128`, SHA-256 `90127b7e...`, `test_query_history=NONE`). |
| **Dual-Target Control-Plane & 7-Target Portable Backends** | **`PASS` (7/7 Targets + Zero-Recompile Gate)** | [`src/omdrv_emit_ctrl.om`](src/omdrv_emit_ctrl.om) (`vfio` + `baremetal`, 6/6 contracts) & [`src/omdrv_emit_portable.om`](src/omdrv_emit_portable.om): `a64macos` (MacBook host), `aarch64` (Spark host), `x86linux` (`qemu-x86_64`), `rv64` (308 B `EM_RISCV=243` `qemu-riscv64` + 1-bit mutant `rc=1`), `wasm` (`4e91c9ea...`, live `node` Spark+MacBook), `spirv` (`f4eb75ff...`, `spirv-val` Vulkan 1.3 PASS), `intel-xe` (160 B `isa check` PASS, `gpu_silicon=NOT_RUN`), plus Zero-Recompile Future-Chip Gate (`future-chip-2035-ext` valid `rc=0` / over-limit `rc=72`). Receipts: [`receipts/portable_ctrl_emitter.txt`](receipts/portable_ctrl_emitter.txt), [`receipts/portable_7target_gate.txt`](receipts/portable_7target_gate.txt). |
| **Zero-Copy Cross-Device Pipeline** | **`PASS` (Bit-Exact Parity)** | [`contracts/gb20b_nvme_nic_pipeline.omdrv`](contracts/gb20b_nvme_nic_pipeline.omdrv) (`8/8 AEGIS_PASS`, `c01a86d1...`) wired end-to-end (`1,522 B` pure OM-2, SHA-256 `e91f9d01...` bit-exact across MacBook & Spark; 4-stage single-writer handoff + double-writer `-20`, missing-TLBI-fence `-21`, and SM121 ceiling `rc=72` neg controls; [`receipts/portable_zerocopy_pipeline.txt`](receipts/portable_zerocopy_pipeline.txt)). |
| **Live 48-SM GB10 Custom Kernels (Round 1)** | **`FULL_WORKLOAD_GPU_PASS` (`XID_DELTA=0`, `NVIDIA_MODS=0`)** | [`src/omdrv_gb10_runner.om`](src/omdrv_gb10_runner.om), [`src/omdrv_emit_sm121.om`](src/omdrv_emit_sm121.om) (`monk_check` 7/7 + tamper `rc=12`/`17`): Campaign A `OMMA.SF.SP.168128` **`991.227 TFLOP/s`** (`payload_bytes=524288`, 3-arm ctrl PASS); Campaign B `HMMA.16816` **`123.778 TFLOP/s`** (`0-ULP` CPU parity); Campaign D 1,000-tick reflex `p50=5808 ns`, `p99=6112 ns`, `misses_100us=0` (`MICROKERNEL_SASS_PASS`); Campaign C stream sweep `BLOCKED_HARDWARE` pending Round 2 recovery + Campaigns E–H ([`docs/evidence/gb10_silicon_summary.txt`](docs/evidence/gb10_silicon_summary.txt)). |

---

## Quick Start (Pure Seeded OM-2)

```sh
# 1. Static hazard audit (must exit 0 CLEAN)
~/.local/bin/omega-inspector scan src/omdrv_cc.om --strict --json

# 2. Build unified CLI on Apple Silicon macOS
{ printf 'target a64macos\n'; cat src/omdrv_cc.om; } | ~/.local/bin/omc > build/omdrv_cc \
  && chmod +x build/omdrv_cc && codesign -s - -f build/omdrv_cc

# 3. Build unified CLI on DGX Spark (Linux AArch64)
~/canon/omega-mv/seed/out/omc < src/omdrv_cc.om > build/omdrv_cc && chmod +x build/omdrv_cc

# 4. Run self-test, verify all 9 core contracts, or compile a single contract
./build/omdrv_cc selftest
./build/omdrv_cc emit-all
./build/omdrv_cc compile contracts/gb20b_nvme_nic_pipeline.omdrv
```

---

## License & Trade-Name Notice

Licensed under [`Apache-2.0 WITH LLVM-exception`](LICENSE) (see [`NOTICE`](NOTICE) for trade-name reservations).
