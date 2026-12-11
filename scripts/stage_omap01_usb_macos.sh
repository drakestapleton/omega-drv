#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/stage_omap01_usb_macos.sh
# Turnkey, fail-closed macOS USB staging kit for whole-boot OMAP01.EFI (Rung 3).
# NEVER touches UEFI NVRAM, SPI flash, or internal disks; stages only onto a mounted
# FAT32/ESP external USB volume at /Volumes/<LABEL>/EFI/BOOT/BOOTAA64.EFI.
#
# Usage:
#   sh scripts/stage_omap01_usb_macos.sh --dry-run
#   sh scripts/stage_omap01_usb_macos.sh --volume /Volumes/AIENOSRECOV
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
EFI_SRC="${EFI_SRC:-$ROOT/build/OMAP01.EFI}"
EXPECTED_SHA="017f3f7c6b238c42d646f43d391cee2020bec839ea6c52bf7702541418d417df"
VOL=""
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --volume) VOL="${2:-}"; shift 2 ;;
    --efi)    EFI_SRC="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--dry-run] [--volume /Volumes/<USB_LABEL>] [--efi path/to/OMAP01.EFI]"
      exit 0
      ;;
    *) echo "ERROR: unknown argument: $1" >&2; exit 2 ;;
  esac
done

sha256_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    sha256sum "$1" | awk '{print $1}'
  fi
}

[ -f "$EFI_SRC" ] || { echo "FAIL: missing $EFI_SRC (build via sh qemu/run_omap01_efi_gate.sh)" >&2; exit 1; }
GOT_SHA="$(sha256_file "$EFI_SRC")"
GOT_BYTES="$(wc -c < "$EFI_SRC" | tr -d ' ')"

if [ "$GOT_SHA" != "$EXPECTED_SHA" ]; then
  echo "FAIL: OMAP01.EFI SHA-256 mismatch (got=$GOT_SHA expected=$EXPECTED_SHA)" >&2
  exit 61
fi
echo "OMAP01_EFI_SHA256_PASS bytes=$GOT_BYTES sha256=$GOT_SHA"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY_RUN_OK: ready to stage EFI/BOOT/BOOTAA64.EFI onto mounted FAT32 USB volume (zero NVRAM/SPI writes)"
  exit 0
fi

[ -n "$VOL" ] || { echo "ERROR: specify --volume /Volumes/<USB_LABEL> or --dry-run" >&2; exit 2; }
case "$VOL" in
  /Volumes/*) ;;
  *) echo "FAIL: refusing non-/Volumes/ target ($VOL)" >&2; exit 62 ;;
esac
[ -d "$VOL" ] || { echo "FAIL: USB volume not mounted at $VOL" >&2; exit 1; }

mkdir -p "$VOL/EFI/BOOT"
cp -f "$EFI_SRC" "$VOL/EFI/BOOT/BOOTAA64.EFI"
DST_SHA="$(sha256_file "$VOL/EFI/BOOT/BOOTAA64.EFI")"
[ "$DST_SHA" = "$EXPECTED_SHA" ] || { echo "FAIL: post-copy SHA mismatch ($DST_SHA)" >&2; exit 61; }
printf '%s  EFI/BOOT/BOOTAA64.EFI\n' "$DST_SHA" > "$VOL/OMAP01_SHA256SUMS.txt"
sync
echo "OMAP01_USB_STAGED_OK volume=$VOL file=$VOL/EFI/BOOT/BOOTAA64.EFI sha256=$DST_SHA"
