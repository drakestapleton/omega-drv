#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# gate_rung4_codesign_seed.sh -- Pure Seeded OM-2 Rung 4 Reverse-Driven Silicon Co-Design & Seed Closure Gate
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
INSPECTOR="${INSPECTOR:-$HOME/.local/bin/omega-inspector}"
OS=$(uname -s)
if [ "$OS" = "Darwin" ]; then
  OMC="${OMC:-$HOME/.local/bin/omc}"
else
  OMC="${OMC:-$HOME/omega-mv/seed/out/omc}"
fi

mkdir -p "$ROOT/build" "$ROOT/build/future2035" "$ROOT/receipts"

echo "=== 1. OMEGA-INSPECTOR SCAN --STRICT (src/omdrv_emit_rtl.om) ==="
"$INSPECTOR" scan "$ROOT/src/omdrv_emit_rtl.om" --strict

echo "=== 2. COMPILE & EMIT VERILOG RTL + TESTBENCH ==="
if [ "$OS" = "Darwin" ]; then
  { printf 'target a64macos\n'; cat "$ROOT/src/omdrv_emit_rtl.om"; } | "$OMC" > "$ROOT/build/omdrv_emit_rtl_host"
  chmod +x "$ROOT/build/omdrv_emit_rtl_host"
  codesign -s - -f "$ROOT/build/omdrv_emit_rtl_host" >/dev/null 2>&1
else
  "$OMC" < "$ROOT/src/omdrv_emit_rtl.om" > "$ROOT/build/omdrv_emit_rtl_host"
  chmod +x "$ROOT/build/omdrv_emit_rtl_host"
fi

"$ROOT/build/omdrv_emit_rtl_host" "$ROOT/tables/chips.tsv" "$ROOT/tables/devices.tsv" \
  sm121 gb20b-vfio "$ROOT/build/omdrv_cmdproc_rv64.v" "$ROOT/build/tb_omdrv_cmdproc_rv64.v"
"$ROOT/build/omdrv_emit_rtl_host" "$ROOT/tables/chips.tsv" "$ROOT/tables/devices.tsv" \
  future-chip-2035 gb20b-vfio "$ROOT/build/future2035/omdrv_cmdproc_rv64.v" "$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.v"

echo "=== 2b. NEGATIVE CONTROL: MISSING CHIP TARGET -> RC=4 ==="
set +e
"$ROOT/build/omdrv_emit_rtl_host" "$ROOT/tables/chips.tsv" "$ROOT/tables/devices.tsv" \
  nonexistent-chip gb20b-vfio "$ROOT/build/bad.v" "$ROOT/build/bad_tb.v"
NEG_RC=$?
set -e
if [ "$NEG_RC" -ne 4 ]; then
  echo "FAIL: expected rc=4 for missing chip target, got $NEG_RC"
  exit 1
fi
echo "NEG_CTRL_MISSING_CHIP_PASS rc=4"

if command -v verilator >/dev/null 2>&1; then
  echo "=== 3. VERILATOR --LINT-ONLY -WALL + LIVE COMPILED SIM (sm121 & future-chip-2035) ==="
  verilator --lint-only -Wall "$ROOT/build/omdrv_cmdproc_rv64.v"
  verilator --lint-only -Wall "$ROOT/build/future2035/omdrv_cmdproc_rv64.v"
  verilator --binary --timing -Wall --top-module tb_omdrv_cmdproc_rv64 -Mdir "$ROOT/build/obj_sm121" \
    "$ROOT/build/omdrv_cmdproc_rv64.v" "$ROOT/build/tb_omdrv_cmdproc_rv64.v"
  "$ROOT/build/obj_sm121/Vtb_omdrv_cmdproc_rv64"
  verilator --binary --timing -Wall --top-module tb_omdrv_cmdproc_rv64 -Mdir "$ROOT/build/obj_f2035" \
    "$ROOT/build/future2035/omdrv_cmdproc_rv64.v" "$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.v"
  "$ROOT/build/obj_f2035/Vtb_omdrv_cmdproc_rv64"
fi

if command -v yosys >/dev/null 2>&1; then
  echo "=== 4. YOSYS RTL SYNTHESIS (sm121 & future-chip-2035) ==="
  yosys -q -p "read_verilog $ROOT/build/omdrv_cmdproc_rv64.v; hierarchy -check -top omdrv_cmdproc_rv64; proc; opt; techmap; opt; stat"
  yosys -q -p "read_verilog $ROOT/build/future2035/omdrv_cmdproc_rv64.v; hierarchy -check -top omdrv_cmdproc_rv64; proc; opt; techmap; opt; stat"
fi

if command -v iverilog >/dev/null 2>&1 && command -v vvp >/dev/null 2>&1; then
  echo "=== 5. ICARUS VERILOG CYCLE-EXACT SIMULATION (sm121 & future-chip-2035) ==="
  iverilog -g2005 -Wall -o "$ROOT/build/tb_omdrv_cmdproc_rv64.vvp" \
    "$ROOT/build/omdrv_cmdproc_rv64.v" "$ROOT/build/tb_omdrv_cmdproc_rv64.v"
  vvp "$ROOT/build/tb_omdrv_cmdproc_rv64.vvp"
  iverilog -g2005 -Wall -o "$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.vvp" \
    "$ROOT/build/future2035/omdrv_cmdproc_rv64.v" "$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.v"
  vvp "$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.vvp"
fi

if [ -x "$ROOT/scripts/gate_rung4_fpga_gatesim.sh" ]; then
  echo "=== 5b. POST-SYNTHESIS GATE-LEVEL EQUIVALENCE, NEGATIVE CONTROL & ECP5 FPGA BITSTREAM ==="
  sh "$ROOT/scripts/gate_rung4_fpga_gatesim.sh"
fi

if [ "$OS" = "Linux" ] && [ -f "$HOME/canon/omega-mv/seed/omc/omc.om" ]; then
  echo "=== 6. COLD-BOOT OMC SELF-HOSTING FIXED-POINT (stage1 == stage2) ==="
  "$OMC" < "$HOME/canon/omega-mv/seed/omc/omc.om" > /tmp/r4_omc_s1
  chmod +x /tmp/r4_omc_s1
  /tmp/r4_omc_s1 < "$HOME/canon/omega-mv/seed/omc/omc.om" > /tmp/r4_omc_s2
  chmod +x /tmp/r4_omc_s2
  H1=$(sha256sum /tmp/r4_omc_s1 | awk '{print $1}')
  H2=$(sha256sum /tmp/r4_omc_s2 | awk '{print $1}')
  rm -f /tmp/r4_omc_s1 /tmp/r4_omc_s2
  echo "OMC_STAGE1_SHA256=$H1"
  echo "OMC_STAGE2_SHA256=$H2"
  test "$H1" = "$H2"
fi

echo "=== GATE_RUNG4_CODESIGN_SEED: ALL PASS ==="
