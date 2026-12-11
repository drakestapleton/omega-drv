#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/flash_ecp5_85f.sh
# Turnkey, fail-closed Lattice ECP5-85F (LFE5U-85F-6CABGA756) bitstream verifier & flasher (Rung 4).
#
# Usage:
#   sh scripts/flash_ecp5_85f.sh --dry-run
#   sh scripts/flash_ecp5_85f.sh --target future2035 --dry-run
#   sh scripts/flash_ecp5_85f.sh --board ulx3s   # flashes to attached ECP5-85F via openFPGALoader
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
TARGET="sm121"
BOARD="ulx3s"
DRY_RUN=0

while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="${2:-}"; shift 2 ;;
    --board)  BOARD="${2:-}"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    -h|--help)
      echo "Usage: $0 [--target sm121|future2035] [--board <openFPGALoader-board>] [--dry-run]"
      exit 0
      ;;
    *) echo "ERROR: unknown argument: $1" >&2; exit 2 ;;
  esac
done

case "$TARGET" in
  sm121)
    BIT="$ROOT/build/omdrv_cmdproc_rv64_ecp5_85k.bit"
    EXPECTED_SHA="e92d84d20a29f9c40b08a5f675b0ebe180252f05793d4510ac26d30eff98094a"
    ;;
  future2035)
    BIT="$ROOT/build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit"
    EXPECTED_SHA="bd618d570d45c1da4b1667a67f33e4fe3386c5724deb671cdda0fcbbc9dd5a52"
    ;;
  *)
    echo "FAIL: unknown target '$TARGET' (expected sm121 or future2035)" >&2
    exit 2
    ;;
esac

sha256_file() {
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$1" | awk '{print $1}'
  else
    sha256sum "$1" | awk '{print $1}'
  fi
}

[ -f "$BIT" ] || { echo "FAIL: missing bitstream $BIT (regenerate via sh scripts/gate_rung4_fpga_gatesim.sh)" >&2; exit 1; }
GOT_SHA="$(sha256_file "$BIT")"
GOT_BYTES="$(wc -c < "$BIT" | tr -d ' ')"

if [ "$GOT_SHA" != "$EXPECTED_SHA" ]; then
  echo "FAIL: bitstream SHA-256 mismatch (got=$GOT_SHA expected=$EXPECTED_SHA)" >&2
  exit 61
fi
echo "ECP5_BITSTREAM_SHA256_PASS target=$TARGET bytes=$GOT_BYTES sha256=$GOT_SHA"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY_RUN_OK: ready to run openFPGALoader -b $BOARD $BIT (device LFE5U-85F ID 0x41113043)"
  exit 0
fi

command -v openFPGALoader >/dev/null 2>&1 || {
  echo "FAIL: openFPGALoader not installed (brew install openfpgaloader on macOS, apt install openfpgaloader on Linux)" >&2
  exit 127
}
exec openFPGALoader -b "$BOARD" "$BIT"
