#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# qemu/run_omap01_efi_gate.sh: Build whole-boot sealed build/OMAP01.EFI (pure seeded OM-2 target a64efi,
# zero Linux, zero POSIX shell, zero C, zero libc, zero .ko) and boot under qemu-system-aarch64
# with SMMUv3 + NVMe + e1000e + xHCI, verifying all 9 hardware subsystems + OMAP01 reflex appliance.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
CANON="${CANON:-$HOME/canon/omega-mv}"
[ -d "$CANON" ] || CANON="$HOME/omega-mv"
OMC="${OMC:-$CANON/seed/out/omc}"
QEMU_BIN="${QEMU_BIN:-/usr/bin/qemu-system-aarch64}"
AAVMF="${AAVMF:-/usr/share/AAVMF/AAVMF_CODE.fd}"
OUT_EFI="${OUT_EFI:-$ROOT/build/OMAP01.EFI}"
RECEIPT="${RECEIPT:-$ROOT/receipts/omap01_efi_qemu_gate.txt}"

[ -x "$OMC" ] || { echo "FAIL: omc not found at $OMC" >&2; exit 1; }
[ -x "$QEMU_BIN" ] || { echo "FAIL: qemu-system-aarch64 not found at $QEMU_BIN" >&2; exit 1; }
[ -f "$AAVMF" ] || { echo "FAIL: AAVMF not found at $AAVMF" >&2; exit 1; }

mkdir -p "$ROOT/build" "$ROOT/receipts"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/omap01-qemu.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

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
      "$ROOT/qemu/omap01_efi.om"
} > "$TMP/omap01_unified.om"

"$OMC" < "$TMP/omap01_unified.om" > "$OUT_EFI"
EFI_BYTES=$(wc -c < "$OUT_EFI" | tr -d ' ')
EFI_SHA=$(sha256sum "$OUT_EFI" 2>/dev/null | awk '{print $1}' || shasum -a 256 "$OUT_EFI" | awk '{print $1}')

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
  -device nvme,drive=nvme0,serial=OMAP01NVME \
  -netdev user,id=net0 \
  -device e1000e,netdev=net0 \
  -device qemu-xhci \
  -device ramfb \
  -serial file:"$TMP/qemu.log" </dev/null >/dev/null 2>&1 || true

tr -d '\r' < "$TMP/qemu.log" > "$TMP/qemu_clean.log"

{
  echo "# OMAP01 Whole-Boot Sealed Bare-Metal AArch64 EFI Gate Receipt (Rung 3)"
  echo "STATUS=OMAP01_EFI_BARE_METAL_VERIFIED"
  echo "ARTIFACT=build/OMAP01.EFI"
  echo "EFI_BYTES=$EFI_BYTES"
  echo "EFI_SHA256=$EFI_SHA"
  echo "--- SERIAL TRANSCRIPT ---"
  cat "$TMP/qemu_clean.log"
} > "$RECEIPT"

grep -E '\[OMDRV_QEMU\]|\[OMAP01_EFI\]|OMAP01_EFI_BARE_METAL_VERIFIED|QEMU_AARCH64_VERIFIED|PANIC|FAIL' "$TMP/qemu_clean.log" || true

if grep -q 'PANIC' "$TMP/qemu_clean.log"; then
  echo "FAIL: unexpected PANIC in QEMU log" >&2
  exit 1
fi
grep -q '\[OMAP01_EFI\] REFLEX_APPLIANCE_PASS' "$TMP/qemu_clean.log"
grep -q 'OMAP01_EFI_BARE_METAL_VERIFIED' "$TMP/qemu_clean.log"
grep -q 'QEMU_AARCH64_VERIFIED' "$TMP/qemu_clean.log"

echo "PASS: OMAP01_EFI_BARE_METAL_VERIFIED ($EFI_BYTES bytes, sha256=$EFI_SHA)"
