# Rung 4 Verification Receipt — Reverse-Driven Silicon Co-Design & Seed-Crystal Closure

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv` + `omega-resir` + `omega-mv`
- **Pure-OM-2 RTL Synthesizer:** `src/omdrv_emit_rtl.om` (`omega-inspector scan --strict`: `CLEAN`, `0` spill registers, `max_regs=14`, `0` C/gcc, `0` Python)
- **Generated Synthesizable RTL:** `build/omdrv_cmdproc_rv64.v` (`sha256=452c231c89bc2aa37616a411c4d5e5e9612178cc17954451867a5d159066a5f0`, bit-exact on MacBook ARM64 & Spark AArch64)
- **Generated Testbench:** `build/tb_omdrv_cmdproc_rv64.v` (`sha256=d68336b852cdafc00299482809e2aba0e87444c63f61dbb9fe4584bc62788326`, bit-exact on MacBook ARM64 & Spark AArch64)
- **Lean 4 Proof:** `proofs/OmegaSiliconCoDesign.lean` (`Lean 4.36.0`, `-DwarningAsError=true`, `11/11` theorems, `0 sorry`, `0 native_decide`).
  - `#print axioms OmegaDrv.SiliconCoDesign.rtl_qmd_smem0_unreachable`: `axioms: [propext]`
  - `#print axioms OmegaDrv.SiliconCoDesign.rtl_zero_illegal_grants_trace`: `axioms: [propext]`
  - `broken_model_controls`: `neg_ctrl_rtl_inv1_cap`, `neg_ctrl_rtl_inv2_mmio`, `neg_ctrl_rtl_inv3_dma`, `neg_ctrl_rtl_inv4_rmr`, `neg_ctrl_rtl_inv8_regs`, `neg_ctrl_rtl_inv8_smem`, `neg_ctrl_rtl_inv9_smem0` (all 7 hardware faults refuted with `mmioGrant = false, safeCmd = 0`).
- **Hardware Scope:** `RTL_SIM_AND_SYNTH_VERIFIED` + `SELF_HOSTING_BOOTSTRAP_VERIFIED` (FPGA bitstream / physical ASIC tape-out remains `NOT_RUN`).

## Verified Results

| Oracle / Gate | Outcome | Evidence |
| :--- | :--- | :--- |
| Table-Driven Synthesis (`chips.tsv` + `devices.tsv`) | `PASS` | `chips_rows=28`, `devices_rows=19`, `tables_fnv=0xdeeb3cd577ff19b5` |
| Cross-Platform RTL SHA-256 Parity (MacBook vs Spark) | `PASS` | Identical `452c231c...66a5f0` (`omdrv_cmdproc_rv64.v`) and `d68336b8...788326` (`tb_omdrv_cmdproc_rv64.v`) |
| Verilator 5.054 (`--lint-only -Wall` + live compiled C++ sim) | `PASS` | `0` warnings, `0` errors; **`VERILATOR_LIVE_CPP_SIM: PASS fails=0 blocked_cnt=7 illegal_grants=0`** |
| Yosys 0.71+post RTL Synthesis (`synth; techmap; stat`) | `PASS` | `2,003` cells (`965 $_AND_`, `463 $_OR_`, `298 $_NOT_`, `190 $_XOR_`, `41 $_MUX_`, `37 $_DFFE_PN0P_`, `9 $_DFF_PN0_`), `0` combinational loops |
| Icarus Verilog (`iverilog -g2005 -Wall` + `vvp`) | `PASS` | `OMDRV_RTL_SIM_PASS valid=1 blocked_faults=7 illegal_grants=0` (incl. `INV-9 QMD SMEM=0 -> fault 29, mmio_grant=0, safe_cmd=0`) |
| Lean 4 Hardware Safety (`OmegaSiliconCoDesign.lean`) | `PASS` | `11/11` theorems (`rtl_qmd_smem0_unreachable`, `rtl_zero_illegal_grants_trace`, `7/7` fault neg ctrls, axioms `[propext]`) |
| Cold-Boot `omc` Self-Hosting (`stage1 == stage2`) | `PASS` | `OMC_PINNED == STAGE1 == STAGE2 == 28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072`; stage2 recompiled `omsci_rsi_harvest`, `omap_reflex_appliance`, and `omdrv_emit_rtl` bit-identically |
| `< 4 KiB` Seed Crystal Reference (`omega-resir`) | `PASS` | `baremetal_artifacts/payload.seed` (`383 B`, `< 4 KiB` `ORESSD01` seed) + `BOOTAA64.EFI` (`13,824 B`) |
