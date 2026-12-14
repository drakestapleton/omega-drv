# Unified GB20B Host Adapter (`OMADP01`) Verification Receipt (2026-12-14)

**Verdict:** `CPU_AND_QEMU_SMMUV3_PASS` (`live_gb10_silicon=NOT_RUN`, `XID_DELTA=0`, `nvram_writes=0`)
**Execution Scope:** `HOST_AND_QEMU_AARCH64` (100% pure seeded `OM-2`, zero C, zero `gcc`, zero Python, zero `.ko` kernel modules, zero UEFI NVRAM or SPI flash writes)
**Effect:** `100% (3/3 static CLEAN, 20/20 host dual-backend negative controls, 10/10 live QEMU AArch64 SMMUv3 negative controls, 3-way bit-exact digest 0x1d3c8e3e2c49114c)`
**Date (UTC):** `2026-12-14`
**Repository:** `omega-drv` (`Apache-2.0 WITH LLVM-exception`)
**Compiler:** `~/canon/omega-mv/seed/out/omc` (`SHA-256 28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072`)

## What This Unlocks

One pure-Omega caller can now drive GB20B `BAR0` MMIO, SMMUv3 DMA mapping, Aegis 4-step `CMD_TLBI + CMD_SYNC` teardown, doorbell kicks, and reset safety checks through a single adapter (`src/omdrv_gb20b_adapter.om`) and swap between the **Linux `vfio-pci` backend (`1`)** and the **bare-metal `SPARK.EFI` / QEMU EFI backend (`2`)** with bit-exact state parity (`0x1d3c8e3e2c49114c`) and zero duplicated safety logic.

## 1. Delivered Pure-OM-2 Artifacts

| File | Role |
|---|---|
| `src/omdrv_gb20b_adapter.om` | Reusable dual-compatible `OM-1`/`OM-2` Unified GB20B Host Adapter (`OMADP01`) enforcing `INV-1..INV-7`, Spark IOMMU Group 20 reserved MSI/RMR spans (`0x08000000`, `0xa1600000`, `0x280000000`), `CCA=0` non-WB guard, `forbid-flr-sbr` reset policy, and Aegis 4-step zero-UAF teardown. |
| `tests/omdrv_gb20b_adapter_test.om` | Host dual-backend test harness running the identical GB20B workload + 10 negative controls on both `ADP_BACKEND_LINUX_VFIO` and `ADP_BACKEND_BAREMETAL_EFI` (`20/20` negative controls + bit-exact digest parity). |
| `qemu/omdrv_adapter_qemu_efi.om` | Real `target a64efi` PE32+ bare-metal realization (`build/OMDRV_ADAPTER_QEMU.EFI`, `152,064 B`, `SHA-256 f19bbe3e51d0fa381cf6c9932815c83eab48655b9e1ffcfcfcd69e1d586f5b7b`) wired directly to live QEMU ARM SMMUv3 hardware (`smmu_map_span` / `smmu_unmap_span`). |
| `scripts/gate_gb20b_adapter.sh` | Standalone reproducible 4-stage gate (`omega-inspector`, host dual-backend parity, live QEMU AArch64 SMMUv3 boot, 3-way digest lock). |

## 2. Verification Matrix & Negative Controls

| Stage / Control | Measured Output | Status |
|---|---|---|
| `[1/4]` `omega-inspector scan --strict --json` | `3/3 CLEAN` (`src/omdrv_gb20b_adapter.om`, `tests/omdrv_gb20b_adapter_test.om`, `qemu/omdrv_adapter_qemu_efi.om`) | `PASS` |
| `[2/4]` Host Linux-VFIO backend (`ADP_BACKEND_LINUX_VFIO`) | `digest=0x1d3c8e3e2c49114c`, `10/10` negative controls (`rc=40..51`), exact backend call counts (`3 r32, 1 w32, 2 map, 2 unmap, 2 fence, 1 doorbell`) | `PASS` |
| `[2/4]` Host Bare-Metal-EFI backend (`ADP_BACKEND_BAREMETAL_EFI`) | `digest=0x1d3c8e3e2c49114c`, `10/10` negative controls (`rc=40..51`), exact backend call counts, `nvram_writes=0` | `PASS` |
| `[3/4]` Live QEMU AArch64 SMMUv3 (`OMDRV_ADAPTER_QEMU.EFI`) | `LIVE_SMMUV3_READY base=0x0000000009050000 stream_handle=1`, `QEMU_GB20B_ADAPTER_VERIFIED backend=baremetal_efi smmuv3_live=1 neg_ctrls=10/10 nvram_writes=0`, `0` panics | `PASS` |
| `[4/4]` 3-Way Cross-Backend Parity | `linux_vfio == baremetal_efi_host == qemu_live_smmuv3 == 0x1d3c8e3e2c49114c` | `PASS` |
| Live Physical GB10 Silicon Run | `NOT_RUN` (CPU + QEMU AArch64 SMMUv3 milestone scope only; zero live GPU/UEFI/NVRAM touch) | `NOT_RUN` |

## 3. Reproduction

```sh
sh scripts/gate_gb20b_adapter.sh
sh scripts/gate_all.sh
sha256sum -c docs/evidence/SHA256SUMS.txt
```
