# Rung 4 Verification Receipt — `< 4 KiB` Seed-to-Planetary-Node Cold-Boot Across All 4 Rungs

- **Date (UTC):** `2026-12-10`
- **Repository:** `omega-drv` (orchestrating pure-OM-2 cold-boot across `omega-resir`, `omega-mv`, `omega-million`, `omega-proof-ai`, `omega-droid-net`, and `omega-drv`)
- **1-Script Cold-Boot Gate:** `gate_coldboot_seed_to_all4.sh` (`0` C, `0` gcc, `0` Python in core builds)
- **Hardware Scope:**
  - `COLDBOOT_ALL4_VERIFIED` (CPU-only cross-platform build & verification)
  - `gpu_silicon=NOT_RUN` (0% GB10 GPU touched; Spark CPU-only `nice -n 19`)
  - `physical_uefi_boot=NOT_RUN` (zero UEFI NVRAM/SPI mutations)
- **Verified Hosts:**
  1. **MacBook (Apple Silicon `Darwin / arm64`):** `16` pure-OM-2 binaries built (`a64macos` + `a64linux` + `x86linux` + `a64efi`) + `omc-epoll` bootstrapped + live 100k-tick `OMAP01` host smoke `OK`
  2. **DGX Spark (`Linux / aarch64`, CPU-only `nice -n 19`):** `13` pure-OM-2 binaries built (`a64linux` + `x86linux` + `a64efi`) + `stage1 == stage2` fixed-point `OK` on both canonical `28fca13d...` and bootstrapped HEAD `6ac2b1e7...` + `omc-epoll` bootstrapped + live 100k-tick `OMAP01` host smoke `OK`

## 1. `< 4 KiB` `ORESSD01` Seed Verification & Negative Control

| Check | MacBook (`Darwin / arm64`) | DGX Spark (`Linux / aarch64`) |
| :--- | :--- | :--- |
| Seed Artifact | `omega-resir/baremetal_artifacts/payload.seed` | `omega-resir/baremetal_artifacts/payload.seed` |
| Exact Size (`<= 4,096 B`) | **`383 B`** (`PASS`) | **`383 B`** (`PASS`) |
| Magic Header | `ORESSD01` (`PASS`) | `ORESSD01` (`PASS`) |
| SHA-256 | `94b8daa01e09f2c9f90601e11d8b5ec58668e7f825e5d099f31f5c7945839c57` | `94b8daa01e09f2c9f90601e11d8b5ec58668e7f825e5d099f31f5c7945839c57` |
| Pure-OM-2 `resir_tool seed-verify` | `ORESSD01_VERIFY PASS bytes=383 ores_bytes=216 chips=1 ir=ORES02 semantic_id=76b9de50923676ec3ffdae9da76d879e31fef6bd2d7450c1b6f638adac929987` | `ORESSD01_VERIFY PASS bytes=383 ores_bytes=216 chips=1 ir=ORES02 semantic_id=76b9de50923676ec3ffdae9da76d879e31fef6bd2d7450c1b6f638adac929987` |
| Neg Ctrl (1-bit tamper at offset 120) | `rc=74` (`PASS`) | `rc=74` (`PASS`) |

## 2. `omc` Self-Hosting Fixed-Point Verification

| Stage / Host | Target | SHA-256 | Status |
| :--- | :--- | :--- | :--- |
| Spark Canonical Pinned `canon/omega-mv/seed/out/omc` (`pinned == stage1 == stage2`) | `a64linux` | `28fca13d44054e26f78c33d1753fd5c005d08e9144d95985c90bd75b60885072` | `PASS` |
| Spark Cold-Booted `omega-mv` HEAD `omc.om` from `28fca13d...` (`head_s1 == head_s2`) | `a64linux` | `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` | `PASS` |
| MacBook Cross-Build of `omega-mv` HEAD `omc.om` to `a64linux` | `a64linux` | `6ac2b1e7bd9b37f8800a0199960f9cb8170707d9fc58f51f3f00125a2d070173` | `PASS` (Bit-Exact MacBook == Spark) |
| MacBook `omega-mv-macos/seed/omc/omc.om` (`stage1 == stage2`) | `a64macos` | `f57704d31b8bf228d37e0c1b694bfd5f3e88306acb9ff5adfc357e1d9cccaf34` | `PASS` |
| Cold-Booted `omc-epoll` (UDP `sendto`/`recvfrom` from `omega-million/omc-epoll/omc.om`) | `a64macos` / `a64linux` | Mac: `f790fea49edba83d55a195dce637ca6ab6e34a44d7e2708a9774b1457d850edc` (`1,183,856 B`); Spark: bootstrapped on-the-fly (`PASS`) | `PASS` |

## 3. Static Audit (`omega-inspector scan --strict`, `7/7 PASS`)

Every `.om` engine across Rungs 1–4 passed `omega-inspector scan --strict` (`rc=0`, inspector status `CLEAN`, `reg_over=0`, `param_over6=0`, `unbounded_while=0`, `call_cycles=0`) on BOTH MacBook and Spark:

| Rung | Source File | Scan Result | Functions | `max_regs` | `spill_regs` |
| :--- | :--- | :--- | ---: | ---: | ---: |
| Rung 1 | `omega-proof-ai/src/omsci_rsi_harvest.om` | `PASS` (`CLEAN`, `rc=0`) | `31` | `14` | `0` |
| Rung 2 | `omega-droid-net/src/bounty_market_ombn01.om` | `PASS` (`CLEAN`, `rc=0`) | `43` | `20` | `2` |
| Rung 2 | `omega-droid-net/src/droid_node.om` | `PASS` (`CLEAN`, `rc=0`) | `23` | `19` | `1` |
| Rung 2 | `omega-droid-net/src/wormhole_gene_relay.om` | `PASS` (`CLEAN`, `rc=0`) | `34` | `13` | `0` |
| Rung 3 | `omega-drv/src/omap_reflex_appliance.om` | `PASS` (`CLEAN`, `rc=0`) | `23` | `17` | `1` |
| Rung 3 | `omega-drv/qemu/omap01_efi.om` | `PASS` (`CLEAN`, `rc=0`) | `40` | `14` | `0` |
| Rung 4 | `omega-drv/src/omdrv_emit_rtl.om` | `PASS` (`CLEAN`, `rc=0`) | `16` | `12` | `0` |

## 4. Verified Multi-Target Binary Manifest Across All 4 Rungs

| Rung | Artifact | Target | Bytes (MacBook / Spark) | MacBook SHA-256 | Spark SHA-256 | Cross-Host Parity |
| :--- | :--- | :--- | ---: | :--- | :--- | :--- |
| Rung 1 | `omsci_rsi_harvest` | `a64macos` | `49,696` / — | `45f93d34f33505f0e9a8db1927ed06ad7218fe80ebbad9ba22b2009ed17ed80c` | `—` (macOS-only target) | Host-verified (`Darwin`) |
| Rung 1 | `omsci_rsi_harvest` | `a64linux` | `17,096` / `17,096` | `bd944960f07205285d3961a86d8613d9fa3a6fc48278dc705b5dab50735d69b2` | `bd944960f07205285d3961a86d8613d9fa3a6fc48278dc705b5dab50735d69b2` | **BIT-EXACT** |
| Rung 1 | `omsci_rsi_harvest` | `x86linux` | `106,834` / `107,114` | `9d595b92667afa4dbb54085ed205e5540a39e7d1b1da07a975bed2b0b7d0d2ae` | `8159c78aa646f674ad05ef3aa07da12a9fcec59ddc0d0a480e56ced8fe95e746` | Both PASS (note 1) |
| Rung 2 | `bounty_market_ombn01` | `a64linux` | `69,836` / `69,836` | `83864f40534deff612f3e1f4f02237d20c3f1d962d05f1f028ab1d805ca6f709` | `83864f40534deff612f3e1f4f02237d20c3f1d962d05f1f028ab1d805ca6f709` | **BIT-EXACT** |
| Rung 2 | `bounty_market_ombn01` | `x86linux` | `418,073` / `420,385` | `c59ef48ab893f2b424ed0b54c01f4731d2610437fa3c86db6ee1330804b3b8d6` | `443e8eb29daac74e0e3b6e4f41d63616d3d86ad8c5d9f910e22bfeabf7b15642` | Both PASS (note 1) |
| Rung 2 | `droid_node` | `a64linux` | `139,688` / `139,688` | `1498a5e8ed88cc9282692a13f11aef670c905e0e9f13ed0775e36b20818d0734` | `1498a5e8ed88cc9282692a13f11aef670c905e0e9f13ed0775e36b20818d0734` | **BIT-EXACT** |
| Rung 2 | `droid_node` | `x86linux` | `817,532` / `823,060` | `0b8eaabfa9bc43bba96c6c4df7236697245e754f3324467e17ed5afcbda21743` | `4fc5cc3c0c012bd54d32547b4223fd5a1cf4ca89f1e02b0ab1bea196ddeafaa4` | Both PASS (note 1) |
| Rung 2 | `wormhole_gene_relay` | `a64linux` | `24,828` / `24,828` | `b83d2b31ff7c8a93da309015d75bdc1a1631c86bf4acff5fc56a04e1cdc1a8df` | `b83d2b31ff7c8a93da309015d75bdc1a1631c86bf4acff5fc56a04e1cdc1a8df` | **BIT-EXACT** |
| Rung 2 | `wormhole_gene_relay` | `x86linux` | `147,978` / `147,978` | `1a379626dc0b9c3f059194c7c988ac3c7f6c23c61adb060817e2ccefaa8c1afc` | `1a379626dc0b9c3f059194c7c988ac3c7f6c23c61adb060817e2ccefaa8c1afc` | **BIT-EXACT** |
| Rung 3 | `omap_reflex_appliance` | `a64macos` | `33,184` / — | `6ad00f3d5f047b407e8e0c68c04e6f4501d8406eec7e1940ff392ecea497807a` | `—` (macOS-only target) | Host-verified (`Darwin`) |
| Rung 3 | `omap_reflex_appliance` | `a64linux` | `12,612` / `12,612` | `cc52ce1818b4ef94d59dc57df7ddc777e4f77f0fa59449a0ac4927fec9024484` | `cc52ce1818b4ef94d59dc57df7ddc777e4f77f0fa59449a0ac4927fec9024484` | **BIT-EXACT** |
| Rung 3 | `omap_reflex_appliance` | `x86linux` | `76,631` / `77,205` | `287a8c71eceee180a450ce6e56fd4e0995b77b0487d3f7e79522cba13abd412d` | `2f919bebf236ecf0b633740b235109d298162c67cd73408455b31623e6c7f3c7` | Both PASS (note 1) |
| Rung 3 | `OMAP01.EFI` | `a64efi` | `164,352` / `164,352` | `9ee3a7281c201a56795fe9391448a62ca1fbf2ac029c691aa45e4cc4a6561005` | `9ee3a7281c201a56795fe9391448a62ca1fbf2ac029c691aa45e4cc4a6561005` | **BIT-EXACT** |
| Rung 4 | `omdrv_emit_rtl` | `a64macos` | `49,696` / — | `56aee4f227b4932595b329dfa1f7dfa98d979a9f998db7440666fb2348159539` | `—` (macOS-only target) | Host-verified (`Darwin`) |
| Rung 4 | `omdrv_emit_rtl` | `a64linux` | `18,800` / `18,800` | `a7d4ae7acb8b6a6e502ffa55ac0ab0a8537023b7d48a5e8487181f8e6f45a4aa` | `a7d4ae7acb8b6a6e502ffa55ac0ab0a8537023b7d48a5e8487181f8e6f45a4aa` | **BIT-EXACT** |
| Rung 4 | `omdrv_emit_rtl` | `x86linux` | `93,583` / `93,905` | `e6a0d7fa4aedea49cd2903bf3ae270bcbc25d0146c117b827b01af03e723ded5` | `fa80e6462ee5690c5422661c27de2b743e55d9139bbb14841d62ca7958a1d1c0` | Both PASS (note 1) |

> **Note 1 (`x86linux` codegen delta):** All `6/6` `a64linux` binaries, `OMAP01.EFI` (`a64efi`), `wormhole_gene_relay-x86linux`, and the cross-built `omega-mv` HEAD `omc` (`6ac2b1e7...`) are **100% bit-exact** between MacBook and Spark (`8/13` cross-host binaries + compiler). The remaining `5` `x86linux` outputs differ slightly in byte length because MacBook's `omc-macos` (`omega-mv-macos` `Dec 5`) predates `omega-mv` commit `dbc6fed8c` (`Dec 8`, `x86linux` `sp_mop` budget in `sp_fin`), which Spark's cold-booted `omega-mv` HEAD `omc` (`6ac2b1e7...`) includes. Rung 2 network/sandbox daemons (`bounty_market_ombn01`, `droid_node`, `wormhole_gene_relay`) target Linux static ELF (`a64linux` + `x86linux`) rather than `a64macos` because they invoke Linux `dupfd`/socket/epoll syscalls.

## 5. Live Host Execution Smoke Check (`OMAP01` 100,000-Tick Reflex Appliance)

| Host | Target | Ticks / Mutants Blocked / Unsafe MMIO | Latency (`p50` / `p99` / `max`) | Flight-Recorder SHA-256 Chain Root |
| :--- | :--- | :--- | :--- | :--- |
| MacBook (`Darwin / arm64`) | `a64macos` | `100,000` / `1,000/1,000` / `0` | `3,000 ns` / `8,000 ns` / `80,833 ns` (`0` misses `>100us`) | `4c5c2a393c694b3a074244229947c912aa6642c3f98e7241ee7490ab1a788c16` |
| DGX Spark (`Linux / aarch64`) | `a64linux` | `100,000` / `1,000/1,000` / `0` | `3,000 ns` / `4,500 ns` / `35,984 ns` (`0` misses `>100us`) | `4c5c2a393c694b3a074244229947c912aa6642c3f98e7241ee7490ab1a788c16` |

## 6. Honest Boundaries (`NOT_RUN`)

- **Physical UEFI USB Boot of `OMAP01.EFI` / `BOOTAA64.EFI`:** `NOT_RUN` (zero UEFI NVRAM/SPI mutations; QEMU AArch64 AAVMF verification lives in `qemu/run_omap01_efi_gate.sh` & `receipts/rung3_omap01_receipt.md`).
- **Live GB10 GPU Execution:** `NOT_RUN` in this lane (0% GB10 GPU touched; reserved for `rung1-rsi-4h-v2-gb10`).
