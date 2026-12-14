#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/gate_gb20b_adapter.sh: Build & verify Unified Pure-OM-2 GB20B Host Adapter (OMADP01)
# across (1) static omega-inspector audit, (2) Linux-VFIO vs Bare-Metal-EFI host dual-backend
# parity + 20 negative controls, and (3) live QEMU AArch64 bare-metal EFI + ARM SMMUv3 boot.
# Strictly CPU/QEMU-only; touches zero live Spark GPU hardware, UEFI NVRAM, or SPI flash.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"

OS="$(uname -s)"
if [ "$OS" = "Darwin" ]; then
  OMC="${OMC:-$HOME/.local/bin/omc}"
  IS_MAC=1
else
  CANON="${CANON:-$HOME/canon/omega-mv}"
  OMC="${OMC:-$CANON/seed/out/omc}"
  IS_MAC=0
fi
INSPECTOR="${INSPECTOR:-$HOME/.local/bin/omega-inspector}"
QEMU_BIN="${QEMU_BIN:-/usr/bin/qemu-system-aarch64}"
AAVMF="${AAVMF:-/usr/share/AAVMF/AAVMF_CODE.fd}"

[ -x "$OMC" ] || { echo "FAIL: omc not found at $OMC" >&2; exit 1; }
[ -x "$INSPECTOR" ] || { echo "FAIL: omega-inspector not found at $INSPECTOR" >&2; exit 1; }

TMP="$(mktemp -d "${TMPDIR:-/tmp}/omdrv-adp.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT

echo "=== [1/4] STATIC HAZARD AUDIT (omega-inspector --strict --json) ==="
for f in src/omdrv_gb20b_adapter.om tests/omdrv_gb20b_adapter_test.om qemu/omdrv_adapter_qemu_efi.om; do
  res="$("$INSPECTOR" scan "$f" --strict --json)"
  echo "$res" | grep -q '"rc":0,"verdict":"CLEAN"' || { echo "FAIL inspector: $f -> $res" >&2; exit 1; }
  echo "  CLEAN: $f"
done

echo "=== [2/4] HOST DUAL-BACKEND PARITY & 20 NEGATIVE CONTROLS (Linux VFIO == Bare-Metal EFI) ==="
awk '
  BEGIN { in_fn = 0; c = 0; t = 0; g = 0; f = 0 }
  FNR == 1 { in_fn = 0 }
  /^fn / { in_fn = 1 }
  {
    if (in_fn) { fn[++f] = $0 }
    else if (/^const /) { co[++c] = $0 }
    else if (/^text /) { tx[++t] = $0 }
    else if (/^global /) { gl[++g] = $0 }
  }
  END {
    print "om2"
    for (i = 1; i <= c; i++) print co[i]
    for (i = 1; i <= t; i++) print tx[i]
    for (i = 1; i <= g; i++) print gl[i]
    print ""
    for (i = 1; i <= f; i++) print fn[i]
  }
' src/omdrv_gb20b_adapter.om tests/omdrv_gb20b_adapter_test.om > "$TMP/adp_host_merged.om"

if [ "$IS_MAC" -eq 1 ]; then
  { printf 'target a64macos\n'; cat "$TMP/adp_host_merged.om"; } | "$OMC" > "$TMP/adp_host_test"
  chmod +x "$TMP/adp_host_test"
  codesign -s - -f "$TMP/adp_host_test" >/dev/null 2>&1
else
  "$OMC" < "$TMP/adp_host_merged.om" > "$TMP/adp_host_test"
  chmod +x "$TMP/adp_host_test"
fi

"$TMP/adp_host_test" > "$TMP/host_out.txt"
cat "$TMP/host_out.txt"
grep -q "OMDRV_GB20B_ADAPTER_TEST: PASS" "$TMP/host_out.txt"
HOST_DIGEST="$(sed -n 's/.*backend=linux_vfio PASS digest=0x//p' "$TMP/host_out.txt" | head -n 1)"
EFI_DIGEST="$(sed -n 's/.*backend=baremetal_efi PASS digest=0x//p' "$TMP/host_out.txt" | head -n 1)"
[ -n "$HOST_DIGEST" ] && [ "$HOST_DIGEST" = "$EFI_DIGEST" ] || { echo "FAIL host digest mismatch: $HOST_DIGEST vs $EFI_DIGEST" >&2; exit 1; }
echo "  PASS host_dual_backend_digest=0x$HOST_DIGEST (20/20 neg_ctrls)"

if [ "$IS_MAC" -eq 1 ] || [ ! -x "$QEMU_BIN" ] || [ ! -f "$AAVMF" ] || [ ! -d "$CANON/aienux/kernel/hal" ]; then
  echo "=== [3/4] QEMU AARCH64 BARE-METAL EFI GATE: SKIPPED (host lacks QEMU/AAVMF/canon HAL) ==="
  echo "OMDRV_GB20B_ADAPTER_GATE: HOST_ONLY_PASS digest=0x$HOST_DIGEST"
  exit 0
fi

echo "=== [3/4] LIVE QEMU AARCH64 BARE-METAL EFI + ARM SMMUv3 GATE ==="
mkdir -p "$ROOT/build"
OUT_EFI="$ROOT/build/OMDRV_ADAPTER_QEMU.EFI"
{
  printf 'target a64efi\nom2\n'
  cat "$CANON/seed/a64efi/efirt.om" \
      "$CANON/aienux/kernel/arm64/fwops.om" \
      "$CANON/aienux/kernel/arm64/uart.om" \
      "$CANON/aienux/kernel/arm64/frames.om" \
      "$CANON/aienux/kernel/arm64/acpi.om" \
      "$CANON/aienux/kernel/arm64/mmu.om" \
      "$CANON/aienux/kernel/arm64/gicv3.om" \
      "$CANON/aienux/kernel/arm64/smp.om" \
      "$CANON/aienux/kernel/hal/iort.om" \
      "$CANON/aienux/kernel/hal/bar0_mmio.om" \
      "$CANON/aienux/kernel/hal/pcie.om" \
      "$CANON/aienux/kernel/hal/smmuv3.om" \
      "$ROOT/src/omdrv_gb20b_adapter.om" \
      "$ROOT/qemu/omdrv_adapter_qemu_efi.om"
} > "$TMP/adp_qemu_unified.om"

"$OMC" < "$TMP/adp_qemu_unified.om" > "$OUT_EFI"
EFI_BYTES="$(wc -c < "$OUT_EFI" | tr -d ' ')"
EFI_SHA="$(sha256sum "$OUT_EFI" | awk '{print $1}')"

mkdir -p "$TMP/esp/EFI/BOOT"
cp "$OUT_EFI" "$TMP/esp/EFI/BOOT/BOOTAA64.EFI"
truncate -s 16M "$TMP/nvme.img"

timeout 60 "$QEMU_BIN" \
  -machine virt,gic-version=3,its=on,virtualization=on,iommu=smmuv3 \
  -cpu max -smp 1 -m 2048 \
  -bios "$AAVMF" \
  -nographic -display none -monitor none -no-reboot \
  -drive if=none,id=esp0,format=raw,file=fat:rw:"$TMP/esp" \
  -device virtio-blk-device,drive=esp0 \
  -drive if=none,id=nvme0,format=raw,file="$TMP/nvme.img" \
  -device nvme,drive=nvme0,serial=OMADP01NVME \
  -serial file:"$TMP/qemu.log" </dev/null >/dev/null 2>&1 || true

tr -d '\r' < "$TMP/qemu.log" > "$TMP/qemu_clean.log"
grep -E '\[OMDRV_ADAPTER_QEMU\]|QEMU_GB20B_ADAPTER_VERIFIED|OMDRV_ADAPTER_QEMU_FAIL|PANIC' "$TMP/qemu_clean.log" || true

if grep -q 'PANIC' "$TMP/qemu_clean.log"; then
  echo "FAIL: unexpected PANIC in QEMU log" >&2
  exit 1
fi
if grep -q 'OMDRV_ADAPTER_QEMU_FAIL' "$TMP/qemu_clean.log"; then
  echo "FAIL: OMDRV_ADAPTER_QEMU_FAIL reported" >&2
  exit 1
fi
grep -q '\[OMDRV_ADAPTER_QEMU\] LIVE_SMMUV3_READY' "$TMP/qemu_clean.log"
grep -q 'QEMU_GB20B_ADAPTER_VERIFIED' "$TMP/qemu_clean.log"

echo "=== [4/4] 3-WAY BIT-EXACT DIGEST PARITY (Linux VFIO == Bare-Metal Host == Live QEMU SMMUv3) ==="
QEMU_DIGEST="$(sed -n 's/.*BARE_METAL_EFI_BACKEND PASS digest=0x//p' "$TMP/qemu_clean.log" | head -n 1 | tr 'A-F' 'a-f')"
[ "$QEMU_DIGEST" = "$HOST_DIGEST" ] || { echo "FAIL 3-way digest mismatch: host=0x$HOST_DIGEST qemu=0x$QEMU_DIGEST" >&2; exit 1; }
echo "  PASS 3way_digest=0x$QEMU_DIGEST efi_bytes=$EFI_BYTES efi_sha256=$EFI_SHA"
echo "OMDRV_GB20B_ADAPTER_GATE: PASS (static=3/3 host_dual=20/20_nc qemu_smmuv3=PASS 3way_digest=0x$QEMU_DIGEST)"
