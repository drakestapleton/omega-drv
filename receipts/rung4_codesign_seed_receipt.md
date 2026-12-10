# Rung 4 Verification Receipt — Reverse-Driven Silicon Co-Design & Seed-Crystal Closure

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv` + `omega-resir` + `omega-mv`
- **Pure-OM-2 Dynamic Table-Driven RTL Synthesizer:** `src/omdrv_emit_rtl.om` v2 (`omega-inspector scan --strict`: `CLEAN`, `0` spill registers, `max_regs=12`, `0` C/gcc, `0` Python) — dynamically parses `ngpr`, `smem`, `bar0_bytes`, `dma_min_iova`, `dma_max_iova` from `tables/chips.tsv` & `tables/devices.tsv` for arbitrary `<chip_id> <dev_id>` targets, failing closed (`rc=4`) if missing.
- **Generated Synthesizable RTL (`sm121` + `gb20b-vfio`):** `build/omdrv_cmdproc_rv64.v` (`MAX_REGS=64`, `MAX_SMEM=101376`, `BAR0_SZ=67108864`, `DMA_MIN=0xc0000000`, `DMA_MAX=0x280000000`; `sha256=10bebc4d5745078826303770c8de2b2694abb75a9838b73c98afb004cd818f2a`, bit-exact MacBook == Spark) & `build/tb_omdrv_cmdproc_rv64.v` (`sha256=ad0344ac56082ccd54bf2dde13f576475c3a67e89c316356ffe19f14ec50c097`).
- **Generated Synthesizable RTL (`future-chip-2035` + `gb20b-vfio`):** `build/future2035/omdrv_cmdproc_rv64.v` (`MAX_REGS=128`, `MAX_SMEM=524288`, `BAR0_SZ=67108864`; `sha256=f22e87c6a4b5aa046c9ccd845d2cdb74f127c4ae16d295fe93c3d88542e81976`, bit-exact MacBook == Spark) & `build/future2035/tb_omdrv_cmdproc_rv64.v` (`sha256=3925636559ac694765d9a6801ad38d83a7724786238a884ebd9fbdf08689bd5a`).
- **Lean 4 Proof:** `proofs/OmegaSiliconCoDesign.lean` (`Lean 4.36.0`, `-DwarningAsError=true`, `11/11` theorems, `0 sorry`, `0 native_decide`).
  - `#print axioms OmegaDrv.SiliconCoDesign.rtl_qmd_smem0_unreachable`: `axioms: [propext]`
  - `#print axioms OmegaDrv.SiliconCoDesign.rtl_zero_illegal_grants_trace`: `axioms: [propext]`
  - `broken_model_controls`: `neg_ctrl_rtl_inv1_cap`, `neg_ctrl_rtl_inv2_mmio`, `neg_ctrl_rtl_inv3_dma`, `neg_ctrl_rtl_inv4_rmr`, `neg_ctrl_rtl_inv8_regs`, `neg_ctrl_rtl_inv8_smem`, `neg_ctrl_rtl_inv9_smem0` (all 7 hardware faults refuted with `mmioGrant = false, safeCmd = 0`).
- **Hardware Scope:** `RTL_SIM_AND_SYNTH_VERIFIED` + `SELF_HOSTING_BOOTSTRAP_VERIFIED` (FPGA bitstream / physical ASIC tape-out remains `NOT_RUN`).

## Verified Results

| Oracle / Gate | Outcome | Evidence |
| :--- | :--- | :--- |
| Dynamic Multi-Chip Table Synthesis (`chips.tsv` + `devices.tsv`) | `PASS` | `chips_rows=28`, `devices_rows=19`, `tables_fnv=0xdeeb3cd577ff19b5`; emits distinct RTL parameters for `sm121` (`MAX_REGS=64, MAX_SMEM=101376`) and `future-chip-2035` (`MAX_REGS=128, MAX_SMEM=524288`) |
| Neg Ctrl: Missing Target (`nonexistent-chip gb20b-vfio`) | `PASS` | `OMDRV_EMIT_RTL_FAIL reason=target_not_found` (`rc=4`) on MacBook & Spark |
| Cross-Platform RTL SHA-256 Parity (MacBook vs Spark) | `PASS` | Bit-exact on all 4 emitted artifacts: `10bebc4d...818f2a` & `ad0344ac...50c097` (`sm121`); `f22e87c6...81976` & `39256365...689bd5a` (`future-chip-2035`) |
| Verilator 5.054 (`--lint-only -Wall` + live compiled C++ sim) | `PASS` | `0` warnings, `0` errors on both chips; **`OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0`** on both `sm121` and `future-chip-2035` |
| Yosys 0.71+post RTL Synthesis (`synth; techmap; stat`) | `PASS` | `sm121`: `2,026` cells (`982 $_AND_`, `469 $_OR_`, `298 $_NOT_`, `190 $_XOR_`, `41 $_MUX_`, `37 $_DFFE_PN0P_`, `9 $_DFF_PN0_`); `future-chip-2035`: `2,027` cells; `0` combinational loops |
| Icarus Verilog (`iverilog -g2005 -Wall` + `vvp`) | `PASS` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` on both `sm121` & `future-chip-2035` (incl. `INV-9 QMD SMEM=0 -> fault 29, mmio_grant=0, safe_cmd=0`) |
| Lean 4 Hardware Safety (`OmegaSiliconCoDesign.lean`) | `PASS` | `11/11` theorems (`rtl_qmd_smem0_unreachable`, `rtl_zero_illegal_grants_trace`, `7/7` fault neg ctrls, axioms `[propext]`) |
| Cold-Boot `omc` Self-Hosting (`stage1 == stage2`) | `PASS` | `OMC_PINNED == STAGE1 == STAGE2 == 28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072` |
| `< 4 KiB` Seed Crystal Reference (`omega-resir`) | `PASS` | `baremetal_artifacts/payload.seed` (`383 B`, `< 4 KiB` `ORESSD01` seed) + `BOOTAA64.EFI` (`13,824 B`) |
