# `omega-drv` Research & Engineering Log

## 2026-12-10 — Wave 1 Architecture & Preregistration (`architect`)
- **Repo initialized:** `/Users/drakestapleton/workspace/omega-drv` (`8e747cc`), canonical `Apache-2.0 WITH LLVM-exception` `LICENSE` (`c4cdd93a...`) and `NOTICE`.
- **Spark read-only survey:** Verified `omc` (`28fca13d...`), `omega-inspector`, `/sys/firmware/acpi/tables/IORT` (`3,904 B`), 4 PCIe endpoints (`144d:a810`, `10ec:8127`, `14c3:7925`, `10de:2e12`), 3 ARM SMMUv3 controllers (`0x13000000`, `0x13800000`, `0x14900000`), and Group 20 reserved regions (`msi` + 2 `direct-relaxable` RMR ranges).
- **Zero-recompile tables:** Authored `tables/chips.tsv` (27 rows, corrected GB10 `l2_kb=24576`, `spark-ring` `l2_kb=49152`, + `amd-mi350x-cdna4`, `nvidia-rubin-r100`, `future-chip-2035`) and `tables/devices.tsv` (18 columns, 18 devices).
- **Contracts:** Authored all 9 declarative `OMDRV01` contracts in `contracts/*.omdrv` and broadcast grammar + 8 Aegis invariants to `@all`.
- **Turing preregistration:** Committed `docs/TURING_PROFILE.md` (`OMDRV01-GB10-TURING-P1`, sealed `D` SHA-256 `e4968827...`, `test_query_history = NONE`) before any GB10 candidate auto-tuning.
