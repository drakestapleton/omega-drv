# Rung 3 Verification Receipt — `OMAP01` Bare-Metal Cyber-Physical Reflex Appliance

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv`
- **Pure-OM-2 Userspace Reflex Source:** `src/omap_reflex_appliance.om` (`omega-inspector scan --strict`: `CLEAN`, `0` C/gcc, `0` libc, `0` Python)
- **Whole-Boot Sealed Bare-Metal EFI Image:** `qemu/omap01_efi.om` -> `build/OMAP01.EFI` (`160,256 bytes`, `sha256=4f1f647e20ce13d742281a84374eafd1433e25091ea54aeb018bf21e1ffd636a`)
- **Lean 4 Temporal-Safety Proof:** `proofs/OmegaApplianceEnvelope.lean` (`Lean 4.36.0`, `-DwarningAsError=true`, `10/10` theorems, `0 sorry`, `0 native_decide`).
  - `#print axioms OmegaDrv.OMAP01.temporal_zero_unsafe_mmio`: `axioms: [propext]`
  - `broken_model_controls`: `neg_ctrl_bad_cap`, `neg_ctrl_mmio_oob`, `neg_ctrl_dma_oob`, `neg_ctrl_rmr_overlap`, `neg_ctrl_envelope_violation`, `neg_ctrl_qmd_smem0` (all 6 refuted with `wroteMmio = false`).
- **Hardware Scope:** `MICROKERNEL_SASS_PASS` (LIVE 48-SM Blackwell GB10 VFIO reflex ring `/tmp/omega_vfio_reflex.shm`, `NVIDIA_MODS=0`, `XID_DELTA=0`, `PID_PRE=PID_POST=118126`) + `QEMU_AARCH64_VERIFIED` (`OMAP01.EFI` on `virt,iommu=smmuv3` with NVMe/e1000e/xHCI) + `CPU_ONLY` (100k-tick cross-platform parity on Apple Silicon macOS & DGX Spark). Unexercised boundary (`OPEN`): physical external PCIe `10ec:8127` / xHCI benchtop cable loopback (no physical loopback cable attached).

## Verified Results

| Check | Outcome | Evidence |
| :--- | :--- | :--- |
| **LIVE 48-SM GB10 VFIO Reflex Ring (`--live-gb10-reflex`)** | **`MICROKERNEL_SASS_PASS`** | `ticks=1000`, `live_gpu_doorbells=990`, `mutants_blocked=10/10`, **`unsafe_gpu_doorbells=0`**, `misses_100us=0`, **`p50=5.5 µs`**, **`p99=12.5 µs`**, `max=24.96 µs`, `flight_chain_root=665a1e1a...5f89a35`, `NVIDIA_MODS=0`, `XID_DELTA=0` |
| 100,000-Tick Reflex Stress (Apple Silicon macOS) | `PASS` | `ticks=100000`, `valid=99000`, `mutants_blocked=1000/1000`, `unsafe_mmio_writes=0`, `misses_100us=0`, `p50=3.0 µs`, `p99=4.5 µs`, `max=40.6 µs` |
| 100,000-Tick Reflex Stress (DGX Spark AArch64) | `PASS` | `ticks=100000`, `valid=99000`, `mutants_blocked=1000/1000`, `unsafe_mmio_writes=0`, `misses_100us=0`, `p50=3.0 µs`, `p99=5.5 µs`, `max=65.7 µs` |
| Cross-Platform FIPS SHA-256 Flight Chain Parity | `PASS` | Bit-exact `flight_chain_root=03d3ca153fd7d6fb2ec92cbe6b8eda3be01f888b654f7bafdd7d9fb9ebf33b2d` on MacBook & Spark |
| Whole-Boot `OMAP01.EFI` under QEMU AArch64 (`SMMUv3+NVMe+NIC+xHCI`) | `PASS` | `OMAP01_EFI_BARE_METAL_VERIFIED`: all 9 hardware subsystems + `10,000`-tick EL1 reflex loop (`100/100` mutants blocked, `unsafe_mmio_writes=0`) |
| Neg Ctrl 1: 1-Bit Flight-Chain Tamper (`--tamper-ctrl`) | `PASS` | `FLIGHT_CHAIN_TAMPER_DETECTED` (`rc=61`) on MacBook & Spark |
| Neg Ctrl 2: Hostile Unauthenticated Actuator Burst (`--bad-cap-ctrl`) | `PASS` | `UNAUTH_CAP_BLOCKED unsafe_mmio_writes=0` (`rc=21`) on MacBook & Spark |
| Lean 4 Temporal Safety (`OmegaApplianceEnvelope.lean`) | `PASS` | `10/10` theorems (`0 sorry`, `0 native_decide`, `-DwarningAsError=true`) |
