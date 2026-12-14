# Unified GB20B Host Adapter Live Physical GB10 Silicon Receipt (2026-12-14)

**Status:** `SYSFS_RESOURCE0_READONLY_NOT_VFIO` (Live Physical GB10 Read-Only BAR0 Identity + 10/10 Fail-Closed Guard Verification; zero SASS/compute launched; `XID_DELTA=0`, `DMESG_DELTA=0`, `NVIDIA_MODS=0`, `nvram_writes=0`)
**Live VFIO SMMUv3 DMA on Current Boot:** `BLOCKED_HARDWARE` (stock default Ubuntu boot has IOMMU Group 20 `direct` non-relaxable RMR carveouts; coordinated M2 early-initrd IORT-override restart currently deferred on `BOARD.md` due to active coworker CPU12/14 jobs)
**Host:** DGX Spark (`NVIDIA_DGX_Spark`, Linux `7.0.0-1019-nvidia`, PCI `000f:01:00.0`, `10de:2e12` GB20B / SM121, AMI UEFI `5.36_0ACUM018`)
**Binary:** Pure Seeded `OM-2` `src/omdrv_gb20b_adapter.om` + `src/omdrv_gb20b_adapter_live.om` (`22,144 B` static AArch64 ELF, `SHA-256 091712d39745716fc995bf8b1a692c2bdd98173ea2e5b79bde654821839fc188`, `omega-inspector scan --strict CLEAN`, `max_regs=11`)
**Compiler:** `~/canon/omega-mv/seed/out/omc` (`SHA-256 28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072`)

## 1. Live Physical GB10 Execution Transcript (Under `BOARD.md` `CLAIM`/`RELEASE`)

```text
PRE_DMESG_LINES=1507 PRE_XID=0 NVIDIA_VFIO_MODS_PRE=0
OMDRV_GB20B_ADAPTER_LIVE (mode=bar0-live scope=SYSFS_RESOURCE0_READONLY_NOT_VFIO):
  physical_gb20b BOOT_0=0x1bb000a1 BOOT_1=0x00000000 BOOT_42=0x1bba1000
  silicon_health FWSEC_0x5e0=0x000000ff GSP_MB0=0x00000000 GSP_CPUCTL=0x00000010 FAULT_ST=0x00000000
  adapter_neg_ctrls PASS blocked=10 phys_writes=0 nvram_writes=0
OMDRV_GB20B_ADAPTER_LIVE: PASS chip=GB20B boot0=0x1bb000a1 boot42=0x1bba1000 digest=0xdf7692e4cc6a6291
LIVE_RC=0 POST_DMESG_LINES=1507 DMESG_DELTA=0 XID_DELTA=0 NVIDIA_VFIO_MODS_POST=0
```

## 2. Verified Live Registers & Fail-Closed Controls

| Check | Measured Live GB10 Result | Status |
|---|---|---|
| Physical GB20B Identity (`gb20b_adp_verify_identity`) | `BOOT_0=0x1bb000a1`, `BOOT_1=0x00000000`, `BOOT_42=0x1bba1000` | `PASS` |
| Physical Silicon Health (`gb20b_adp_bar0_r32`) | `FWSEC_0x5e0=0x000000ff`, `GSP_MB0=0x00000000`, `GSP_CPUCTL=0x00000010`, `FAULT_ST=0x00000000` | `PASS` |
| Adapter Negative Controls (live instance) | `10/10` blocked (`bad_cap=40`, `oob=41`, `ro_boot0=42`, `align=43`, `u64_wrap=44`, `3x resv_rmr=45`, `cca_wb=46`, `flr/sbr=49`), `phys_writes=0`, `nvram_writes=0` | `PASS` |
| Kernel & Module Telemetry | `XID_DELTA=0`, `DMESG_DELTA=0` (`1507 -> 1507`), `NVIDIA_VFIO_MODS=0` | `PASS` |
| Live `--vfio-live` SMMUv3 DMA on GB10 | `BLOCKED_HARDWARE` on stock default boot (`reserved_regions=direct`); ready on next M2 IORT-override boot | `BLOCKED_HARDWARE` |
