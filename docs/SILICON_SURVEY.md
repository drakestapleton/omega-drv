# Silicon & Bus Hardware Survey — DGX Spark GB10 & Cross-Architecture Targets

**Author:** M. Drake Stapleton (`architect` lane, `omega-drv`)  
**Date:** 2026-12-10  
**Scope:** Read-only hardware & firmware discovery on DGX Spark (`spark-b87b`, Linux `7.0.0-1019-nvidia`, AArch64), `omega-resir/chips.tsv`, and `omega-gpu-vfio/src/`.  
**Safety boundary:** Strictly read-only sysfs/PCIe/ACPI inspection. Zero GPU bursts, zero NVMe/10GbE unbinds, zero UEFI/NVRAM/SPI access. Live GPU execution `verdict=NOT_RUN` for this hardware survey document.

---

## 1. Live DGX Spark Host Topology (Observed 2026-12-10)

### 1.1 Grace CPU Complex
- **Cores:** 20 online ARMv9.2 cores (`0-19`, NUMA node 0): 10× `Cortex-X925` + 10× `Cortex-A725`
- **Cache Hierarchy:** L1d `1.3 MiB` (20 instances), L1i `1.3 MiB` (20 instances), L2 `25 MiB` (20 instances), L3 `24 MiB` (2 instances)
- **Blackwell GB10 GPU L2 (Corrected):** `24,576 KiB` (`24 MiB`, 48 SMs, 384 warps) — correcting the legacy `65536 KiB` entry in `omega-resir/chips.tsv` (and `49,152 KiB` for the two-node `spark-ring` view).

### 1.2 Live PCIe Endpoints (`lspci -vvnn` & `/sys/bus/pci/devices`)

| BDF | Vendor:Device | Class | IOMMU Group | BARs | Active Driver | Safety Rule |
|---|---|---|---:|---|---|---|
| `0004:01:00.0` | `144d:a810` (Samsung NVMe, subsys `144d:a801`) | `010802` (NVMe) | 13 | BAR0 `0x62100000` (16 KiB, 64-bit) | `nvme` | **NEVER unbind** (root OS NVMe) |
| `0007:01:00.0` | `10ec:8127` rev 05 (Realtek 10GbE, subsys `10ec:0123`) | `020000` (Ethernet) | 15 | BAR0 I/O `0x40000` (256 B), BAR2 `0x6e900000` (256 KiB), BAR4 `0x6e940000` (16 KiB) | `r8127` | **NEVER unbind** (primary LAN) |
| `0009:01:00.0` | `14c3:7925` (MediaTek Wi-Fi 7, subsys `1a3b:6374`) | `028000` (Network) | 17 | BAR0 `0x73a00000` (2 MiB), BAR2 `0x73c00000` (32 KiB) | `mt7925e` | Read-only survey |
| `000f:01:00.0` | `10de:2e12` rev a1 (NVIDIA GB20B / SM121) | `030000` (VGA/GPU) | 20 | BAR0 `0x24000000` (64 MiB, 64-bit prefetchable) | `vfio-pci` | Exclusively owned by `gb10-silicon`; **Trap 18**: `reset_method=""` (no FLR/SBR) |

PCIe Root Ports: `0000:00:00.0`, `0002:00:00.0`, `0004:00:00.0` (`10de:22ce`), `0007:00:00.0`, `0009:00:00.0` (`10de:22d0`), `000f:00:00.0` (`10de:22d1`).

### 1.3 Platform Devices & ARM SMMUv3 Topology
Three ARM SMMUv3 instances are live under `/sys/class/iommu/`:
- `smmu3.0x0000000013000000` (`arm-smmu-v3.0.auto`)
- `smmu3.0x0000000013800000` (`arm-smmu-v3.1.auto`)
- `smmu3.0x0000000014900000` (`arm-smmu-v3.2.auto`)
- Plus 17 PMCG counters (`arm-smmu-v3-pmcg.3.auto` .. `arm-smmu-v3-pmcg.19.auto`).

Platform ACPI devices in dedicated IOMMU groups:
- `NVDA8000:00..04` (xHCI USB controllers): IOMMU Groups `0, 1, 2, 3, 5`
- `NVDA8001:00`: IOMMU Group `4`
- `NVDA2014:00` (HDA audio controller): IOMMU Group `18`
- `NVDA2861:00`: IOMMU Group `21`
- `NVDA0210:00..02`: IOMMU Groups `22, 23, 24`

### 1.4 ACPI IORT Table (`/sys/firmware/acpi/tables/IORT`) & Group 20 Reserved Regions
- **Table size:** `3,904 bytes` (`rev 6`, `68 nodes`), accessible read-only to root (`-r--------`).
- **Critical RMR Node (`idx=50`, `type=6`):** With early-initrd ACPI override (`/boot/acpi-iort-override.cpio`, zero UEFI/NVRAM touch), `ACPI_IORT_RMR_REMAP_PERMITTED=1` (`flags=0x00000011`), relaxing the 3 carveouts to `direct-relaxable`.
- **Live `/sys/kernel/iommu_groups/20/reserved_regions`:**
  1. `0x0000000008000000 .. 0x00000000080fffff` (`1 MiB`) — `msi` (FORBIDDEN for DMA IOVA)
  2. `0x00000000a1600000 .. 0x00000000b97fffff` (`386 MiB`) — `direct-relaxable` (RMR carveout)
  3. `0x0000000280000000 .. 0x0000000302ffffff` (`2,096 MiB`) — `direct-relaxable` (merged 2,048 MiB + 48 MiB RMR carveouts)

---

## 2. Reference Patterns from `omega-gpu-vfio` & `omega-resir`

- **`omega-gpu-vfio/src/`** establishes the pure-OM-2 VFIO + SMMUv3 userspace substrate:
  - `iort_audit.om`: Pure-OM-2 ACPI IORT parser (`fopen`, `read`, LE decoders, RMR `type=6` inspection).
  - `vfio_probe.om`, `vfio_dma_guard.om`, `vfio_dma_uaf_gate.om`, `vfio_compute_v6.om`: Pure-OM-2 `vfioctl`, `vfiomapw`, `mapnew`, `mapget`/`mapset`, `cpufence`, and zero-UAF DMA guard invariants.
  - Hardware safety guardrails: `reset_method=""` (Trap 18 FLR/SBR mitigation), `disable_idle_d3=1`, `XID_DELTA=0`, and zero-tolerance quarantine of `/dev/aien-gpu`.
- **`omega-resir/chips.tsv`** establishes the 15-column zero-recompile chip dictionary. `omega-drv` extends this model with:
  1. Corrected `tables/chips.tsv` (`28` chips, including corrected GB10 `l2_kb=24576`, `spark-ring` `l2_kb=49152`, plus `b200-sxm`, `amd-mi350x-cdna4`, `nvidia-rubin-r100`, `future-chip-2035`).
  2. New 18-column `tables/devices.tsv` (`18` device-bus targets spanning PCIe VFIO, bare-metal MMIO, NVMe, 10GbE, xHCI, ARM SMMUv3, HDA, Wi-Fi 7, AMD CDNA, Intel Xe GuC, Apple AGX, CXL 4.0, Photonic Fabric, and 2035 NPU).
  3. Declarative `OMDRV01` `.omdrv` contracts unifying register windows, DMA IOVA Aegis bounds, ring-buffer invariants, MSI-X bounds, and SM121 warp/register/scoreboard contracts.

---

## 3. Pin Verification

| Component | Location | Verified SHA-256 / Status |
|---|---|---|
| Spark `omc` | `~/canon/omega-mv/seed/out/omc` | `28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072` (MATCH) |
| Spark `omega-inspector` | `~/.local/bin/omega-inspector` | Present (`184,900 B`) |
| `omega-drv/LICENSE` | `Apache-2.0 WITH LLVM-exception` | `c4cdd93ac70fe25b664c71dff5380032ad3d6b0b4474c43ad4d0edf7c7881fb2` (MATCH) |
