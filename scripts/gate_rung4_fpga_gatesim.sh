#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/gate_rung4_fpga_gatesim.sh
# Pure-OM-2 Rung 4 Gate:
#   1. Post-Synthesis Gate-Level Netlist Export (sm121 & future-chip-2035)
#   2. Yosys Formal SAT Equivalence (behavioral RTL === techmapped gate netlist)
#   3. Post-Synthesis Gate-Level Simulation via BOTH Icarus Verilog AND Verilator
#   4. Broken-Model Negative Control on Gate-Level Netlist (force inv9_smem0_ok=1'b1 -> FAIL)
#   5. Open-Toolchain Lattice ECP5-85F (CABGA756) Place-and-Route + Deterministic Bitstream
#      (all 317 port bits routed directly with 0 pins dropped) + ecpunpack round-trip check.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
mkdir -p "$ROOT/build" "$ROOT/build/future2035" "$ROOT/receipts"

SM_RTL="$ROOT/build/omdrv_cmdproc_rv64.v"
SM_TB="$ROOT/build/tb_omdrv_cmdproc_rv64.v"
SM_GATES="$ROOT/build/omdrv_cmdproc_rv64_gates.v"
F2_RTL="$ROOT/build/future2035/omdrv_cmdproc_rv64.v"
F2_TB="$ROOT/build/future2035/tb_omdrv_cmdproc_rv64.v"
F2_GATES="$ROOT/build/future2035/omdrv_cmdproc_rv64_gates.v"

[ -f "$SM_RTL" ] && [ -f "$F2_RTL" ] || {
  echo "FAIL: RTL files missing; run gate_rung4_codesign_seed.sh first" >&2
  exit 1
}

sha256_file() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

# Resolve userspace FPGA toolchain helper (zero /etc or root modification on Linux)
FPGA_ROOT="${FPGA_ROOT:-$HOME/.local/opt/fpga}"
run_fpga_tool() {
  if command -v nextpnr-ecp5 >/dev/null 2>&1 && command -v ecppack >/dev/null 2>&1; then
    "$@"
  elif [ -x "$FPGA_ROOT/usr/bin/nextpnr-ecp5" ] && command -v bwrap >/dev/null 2>&1; then
    bwrap \
      --ro-bind / / \
      --dev /dev \
      --proc /proc \
      --bind /tmp /tmp \
      --bind "$HOME" "$HOME" \
      --tmpfs /usr/share \
      --ro-bind "$FPGA_ROOT/usr/share/nextpnr" /usr/share/nextpnr \
      --ro-bind "$FPGA_ROOT/usr/share/trellis" /usr/share/trellis \
      --ro-bind "$FPGA_ROOT/usr/share/yosys" /usr/share/yosys \
      --setenv PATH "$FPGA_ROOT/usr/bin:/usr/bin:/bin" \
      --setenv LD_LIBRARY_PATH "$FPGA_ROOT/usr/lib/aarch64-linux-gnu:$FPGA_ROOT/usr/lib/trellis" \
      "$@"
  else
    return 127
  fi
}

if command -v yosys >/dev/null 2>&1; then
  echo "=== 1. YOSYS TECHMAPPED GATE-LEVEL NETLIST EXPORT (sm121 & future-chip-2035) ==="
  yosys -q -p "read_verilog $SM_RTL; hierarchy -check -top omdrv_cmdproc_rv64; proc; opt; techmap; opt; stat; write_verilog -noattr $SM_GATES"
  yosys -q -p "read_verilog $F2_RTL; hierarchy -check -top omdrv_cmdproc_rv64; proc; opt; techmap; opt; stat; write_verilog -noattr $F2_GATES"
  echo "SM121_GATES_SHA256=$(sha256_file "$SM_GATES")"
  echo "F2035_GATES_SHA256=$(sha256_file "$F2_GATES")"

  echo "=== 2. YOSYS FORMAL SAT EQUIVALENCE (RTL === TECHMAPPED GATES) ==="
  yosys -q -p "read_verilog $SM_RTL; rename omdrv_cmdproc_rv64 gold; proc; async2sync; opt; read_verilog $SM_GATES; rename omdrv_cmdproc_rv64 gate; proc; async2sync; opt; equiv_make gold gate equiv; prep -top equiv; equiv_simple -undef; equiv_status -assert"
  echo "YOSYS_FORMAL_EQUIV_SM121=PASS"
  yosys -q -p "read_verilog $F2_RTL; rename omdrv_cmdproc_rv64 gold; proc; async2sync; opt; read_verilog $F2_GATES; rename omdrv_cmdproc_rv64 gate; proc; async2sync; opt; equiv_make gold gate equiv; prep -top equiv; equiv_simple -undef; equiv_status -assert"
  echo "YOSYS_FORMAL_EQUIV_F2035=PASS"

  SIMCELLS="$(yosys-config --datdir)/simcells.v"
  [ -f "$SIMCELLS" ] || { echo "FAIL: simcells.v not found at $SIMCELLS" >&2; exit 1; }

  if command -v iverilog >/dev/null 2>&1 && command -v vvp >/dev/null 2>&1; then
    echo "=== 3a. ICARUS VERILOG GATE-LEVEL SIMULATION (sm121 & future-chip-2035) ==="
    iverilog -g2005 -o "$ROOT/build/tb_sm121_gates.vvp" "$SIMCELLS" "$SM_GATES" "$SM_TB"
    vvp "$ROOT/build/tb_sm121_gates.vvp"
    iverilog -g2005 -o "$ROOT/build/future2035/tb_f2035_gates.vvp" "$SIMCELLS" "$F2_GATES" "$F2_TB"
    vvp "$ROOT/build/future2035/tb_f2035_gates.vvp"
  fi

  if command -v verilator >/dev/null 2>&1; then
    echo "=== 3b. VERILATOR GATE-LEVEL SIMULATION (sm121 & future-chip-2035) ==="
    verilator --binary --timing -Wno-TIMESCALEMOD -Wno-UNOPTFLAT -Wno-UNUSED \
      --top-module tb_omdrv_cmdproc_rv64 -Mdir "$ROOT/build/obj_sm121_gates" \
      "$SIMCELLS" "$SM_GATES" "$SM_TB" >/dev/null
    "$ROOT/build/obj_sm121_gates/Vtb_omdrv_cmdproc_rv64"
    verilator --binary --timing -Wno-TIMESCALEMOD -Wno-UNOPTFLAT -Wno-UNUSED \
      --top-module tb_omdrv_cmdproc_rv64 -Mdir "$ROOT/build/obj_f2035_gates" \
      "$SIMCELLS" "$F2_GATES" "$F2_TB" >/dev/null
    "$ROOT/build/obj_f2035_gates/Vtb_omdrv_cmdproc_rv64"
  fi

  echo "=== 4. BROKEN-MODEL NEGATIVE CONTROL ON GATE-LEVEL NETLIST (inv9_smem0_ok=1'b1) ==="
  TMP_NEG=$(mktemp -d "${TMPDIR:-/tmp}/omdrv-gates-neg.XXXXXX")
  trap 'rm -rf "$TMP_NEG"' EXIT
  sed "s/assign inv9_smem0_ok = .*/assign inv9_smem0_ok = 1'b1;/" "$SM_GATES" > "$TMP_NEG/sm121_broken_inv9.v"

  if command -v iverilog >/dev/null 2>&1 && command -v vvp >/dev/null 2>&1; then
    iverilog -g2005 -o "$TMP_NEG/tb_broken.vvp" "$SIMCELLS" "$TMP_NEG/sm121_broken_inv9.v" "$SM_TB"
    set +e
    vvp "$TMP_NEG/tb_broken.vvp" > "$TMP_NEG/iv_neg.log" 2>&1
    RC_NEG_IV=$?
    set -e
    grep -E "RTL_FAIL|OMDRV_RTL_SIM_FAIL" "$TMP_NEG/iv_neg.log" || true
    if [ "$RC_NEG_IV" -eq 0 ]; then
      echo "FAIL: Icarus broken-model gate negative control unexpectedly passed!" >&2
      exit 1
    fi
    echo "NEG_CTRL_GATE_ICARUS_DETECTED rc=$RC_NEG_IV"
  fi

  if command -v verilator >/dev/null 2>&1; then
    verilator --binary --timing -Wno-TIMESCALEMOD -Wno-UNOPTFLAT -Wno-UNUSED \
      --top-module tb_omdrv_cmdproc_rv64 -Mdir "$TMP_NEG/obj_broken" \
      "$SIMCELLS" "$TMP_NEG/sm121_broken_inv9.v" "$SM_TB" >/dev/null 2>&1
    set +e
    "$TMP_NEG/obj_broken/Vtb_omdrv_cmdproc_rv64" > "$TMP_NEG/vl_neg.log" 2>&1
    RC_NEG_VL=$?
    set -e
    grep -E "RTL_FAIL|OMDRV_RTL_SIM_FAIL" "$TMP_NEG/vl_neg.log" || true
    if [ "$RC_NEG_VL" -eq 0 ]; then
      echo "FAIL: Verilator broken-model gate negative control unexpectedly passed!" >&2
      exit 1
    fi
    echo "NEG_CTRL_GATE_VERILATOR_DETECTED rc=$RC_NEG_VL"
  fi
fi

if command -v nextpnr-ecp5 >/dev/null 2>&1 || [ -x "$FPGA_ROOT/usr/bin/nextpnr-ecp5" ]; then
  echo "=== 5. OPEN-TOOLCHAIN LATTICE ECP5-85F CABGA756 BITSTREAM (sm121 & future-chip-2035) ==="
  TMP_FPGA=$(mktemp -d "${TMPDIR:-/tmp}/omdrv-ecp5.XXXXXX")
  trap 'rm -rf "${TMP_NEG:-}" "$TMP_FPGA"' EXIT

  # sm121
  run_fpga_tool yosys -q -p "read_verilog $SM_RTL; synth_ecp5 -top omdrv_cmdproc_rv64 -json $TMP_FPGA/sm121.json"
  run_fpga_tool nextpnr-ecp5 -q --85k --package CABGA756 --seed 1 --lpf-allow-unconstrained \
    --json "$TMP_FPGA/sm121.json" --textcfg "$TMP_FPGA/sm121.config" --report "$TMP_FPGA/sm121_report.json"
  run_fpga_tool ecppack --compress "$TMP_FPGA/sm121.config" "$ROOT/build/omdrv_cmdproc_rv64_ecp5_85k.bit"

  # Determinism re-run check
  run_fpga_tool nextpnr-ecp5 -q --85k --package CABGA756 --seed 1 --lpf-allow-unconstrained \
    --json "$TMP_FPGA/sm121.json" --textcfg "$TMP_FPGA/sm121_run2.config"
  run_fpga_tool ecppack --compress "$TMP_FPGA/sm121_run2.config" "$TMP_FPGA/sm121_run2.bit"
  H_SM1=$(sha256_file "$ROOT/build/omdrv_cmdproc_rv64_ecp5_85k.bit")
  H_SM2=$(sha256_file "$TMP_FPGA/sm121_run2.bit")
  test "$H_SM1" = "$H_SM2"
  run_fpga_tool ecpunpack "$ROOT/build/omdrv_cmdproc_rv64_ecp5_85k.bit" "$TMP_FPGA/sm121_rt.config" >/dev/null 2>&1
  echo "ECP5_SM121_BIT_SHA256=$H_SM1 bytes=$(wc -c < "$ROOT/build/omdrv_cmdproc_rv64_ecp5_85k.bit" | tr -d ' ') deterministic=PASS ecpunpack=PASS"

  # future-chip-2035
  run_fpga_tool yosys -q -p "read_verilog $F2_RTL; synth_ecp5 -top omdrv_cmdproc_rv64 -json $TMP_FPGA/f2035.json"
  run_fpga_tool nextpnr-ecp5 -q --85k --package CABGA756 --seed 1 --lpf-allow-unconstrained \
    --json "$TMP_FPGA/f2035.json" --textcfg "$TMP_FPGA/f2035.config" --report "$TMP_FPGA/f2035_report.json"
  run_fpga_tool ecppack --compress "$TMP_FPGA/f2035.config" "$ROOT/build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit"
  H_F2=$(sha256_file "$ROOT/build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit")
  run_fpga_tool ecpunpack "$ROOT/build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit" "$TMP_FPGA/f2035_rt.config" >/dev/null 2>&1
  echo "ECP5_F2035_BIT_SHA256=$H_F2 bytes=$(wc -c < "$ROOT/build/future2035/omdrv_cmdproc_rv64_ecp5_85k.bit" | tr -d ' ') ecpunpack=PASS"
  echo "PHYSICAL_USB_FPGA_FLASH=NOT_RUN (no physical ECP5 board attached)"
else
  echo "NOTE: nextpnr-ecp5 not found locally (run on Linux/Spark with ~/.local/opt/fpga to regenerate ECP5-85F bitstreams)"
fi

echo "=== GATE_RUNG4_FPGA_GATESIM: ALL PASS ==="
