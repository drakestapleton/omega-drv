# Rung 3 Verification Receipt — `OMAP01` Bare-Metal Cyber-Physical Reflex Appliance

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv`
- **Pure-OM-2 Userspace Reflex Source:** `src/omap_reflex_appliance.om` (portable `a64macos` + `a64linux`) & `src/omap_gb10_reflex_live.om` (Linux GB10 VFIO reflex ring) — both `omega-inspector scan --strict`: `CLEAN`, `0` C/gcc, `0` libc, `0` Python
- **Whole-Boot Sealed Bare-Metal EFI Image:** `qemu/omap01_efi.om` -> `build/OMAP01.EFI` (`160,256 bytes`, `sha256=017f3f7c6b238c42d646f43d391cee2020bec839ea6c52bf7702541418d417df`)
- **Lean 4 Temporal-Safety Proof:** `proofs/OmegaApplianceEnvelope.lean` (`Lean 4.32.2` & `4.36.0`, `-DwarningAsError=true`, `10/10` theorems: `4` public + `6` broken-model negative controls incl. exact distinct fault-code disambiguation `21/22/23/24/25/29`, `sorry_count: 0`, `native_decide_count: 0`).
  - `#print axioms OmegaDrv.OMAP01.temporal_zero_unsafe_mmio`: `axioms: [propext]`
  - `broken_model_controls`: `neg_ctrl_bad_cap` (`rc=21`), `neg_ctrl_mmio_oob` (`rc=22`), `neg_ctrl_dma_oob` (`rc=23`), `neg_ctrl_rmr_overlap` (`rc=24`, active `RMR=[0x50000000, 0x51000000)` inside DMA window), `neg_ctrl_envelope_violation` (`rc=25`), `neg_ctrl_qmd_smem0` (`rc=29`) — all 6 refuted with `wroteMmio = false` AND distinct fault codes.
- **Hardware Scope:** `MICROKERNEL_SASS_PASS` (LIVE 48-SM Blackwell GB10 VFIO reflex ring `/tmp/omega_vfio_reflex.shm`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `PID_PRE=PID_POST=118126`) + `QEMU_AARCH64_VERIFIED` (`OMAP01.EFI` on `virt,iommu=smmuv3` with NVMe/e1000e/xHCI) + `CPU_ONLY` (100k-tick cross-platform parity on Apple Silicon macOS & DGX Spark with live `all_faults_exercised` runtime assertion `rc=97` if any of the 6 fault codes never fires). Unexercised boundary (`OPEN`): physical external PCIe `10ec:8127` / xHCI benchtop cable loopback (no physical loopback cable attached).

## Verified Results

| Check | Outcome | Evidence |
| :--- | :--- | :--- |
| **LIVE 48-SM GB10 VFIO Reflex Ring (`omap_gb10_reflex_live`)** | **`MICROKERNEL_SASS_PASS`** | `ticks=1000`, `live_gpu_doorbells=990`, `mutants_blocked=10/10`, **`unsafe_gpu_doorbells=0`**, `misses_100us=0`, **`p50=5.5 µs`**, **`p99=12.5 µs`**, `max=24.96 µs`, `flight_chain_root=665a1e1a...5f89a35`, `NVIDIA_MODS=0`, `XID_DELTA=0` |
| 100,000-Tick Reflex Stress (Apple Silicon macOS) | `PASS` | `ticks=100000`, `valid=99000`, `mutants_blocked=1000/1000`, `all_6_faults_exercised=true` (`21/22/23/24/25/29` incl. live `RMR_OVERLAP`), `unsafe_mmio_writes=0`, `misses_100us=0`, `p50=3.0 µs`, `p99=4.5 µs` |
| 100,000-Tick Reflex Stress (DGX Spark AArch64) | `PASS` | `ticks=100000`, `valid=99000`, `mutants_blocked=1000/1000`, `all_6_faults_exercised=true`, `unsafe_mmio_writes=0`, `misses_100us=0`, `p50=3.0 µs`, `p99=5.5 µs` |
| Cross-Platform FIPS SHA-256 Flight Chain Parity | `PASS` | Bit-exact `flight_chain_root=4c5c2a393c694b3a074244229947c912aa6642c3f98e7241ee7490ab1a788c16` on MacBook & Spark |
| Whole-Boot `OMAP01.EFI` under QEMU AArch64 (`SMMUv3+NVMe+NIC+xHCI`) | `PASS` | `OMAP01_EFI_BARE_METAL_VERIFIED` (`sha256=017f3f7c...d417df`): all 9 hardware subsystems + `10,000`-tick EL1 reflex loop (`100/100` mutants blocked, `unsafe_mmio_writes=0`) |
| Neg Ctrl 1: 1-Bit Flight-Chain Tamper (`--tamper-ctrl`) | `PASS` | `FLIGHT_CHAIN_TAMPER_DETECTED` (`rc=61`) on MacBook & Spark |
| Neg Ctrl 2: Hostile Unauthenticated Actuator Burst (`--bad-cap-ctrl`) | `PASS` | `UNAUTH_CAP_BLOCKED unsafe_mmio_writes=0` (`rc=21`) on MacBook & Spark |
| Lean 4 Temporal Safety (`OmegaApplianceEnvelope.lean`) | `PASS` | `10/10` theorems (`4` public + `6` `neg_ctrl_*`, `0 sorry`, `0 native_decide`, `-DwarningAsError=true`, all 10 `#print axioms`-audited, `6/6` distinct fault codes proved) |
