#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# gate_rung3_appliance.sh -- Pure Seeded OM-2 Rung 3 Cyber-Physical Reflex Appliance (OMAP01) Gate
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
INSPECTOR="${INSPECTOR:-$HOME/.local/bin/omega-inspector}"
OS=$(uname -s)
if [ "$OS" = "Darwin" ]; then
  OMC="${OMC:-$HOME/.local/bin/omc}"
else
  OMC="${OMC:-$HOME/omega-mv/seed/out/omc}"
fi

mkdir -p "$ROOT/build" "$ROOT/receipts"

echo "=== 1. OMEGA-INSPECTOR SCAN --STRICT (src/omap_reflex_appliance.om) ==="
"$INSPECTOR" scan "$ROOT/src/omap_reflex_appliance.om" --strict

echo "=== 2. COMPILE omap_reflex_appliance ($OS) ==="
if [ "$OS" = "Darwin" ]; then
  { printf 'target a64macos\n'; cat "$ROOT/src/omap_reflex_appliance.om"; } | "$OMC" > "$ROOT/build/omap_reflex_appliance_host"
  chmod +x "$ROOT/build/omap_reflex_appliance_host"
  codesign -s - -f "$ROOT/build/omap_reflex_appliance_host" >/dev/null 2>&1
else
  "$OMC" < "$ROOT/src/omap_reflex_appliance.om" > "$ROOT/build/omap_reflex_appliance_host"
  chmod +x "$ROOT/build/omap_reflex_appliance_host"
fi

echo "=== 3. 100,000-TICK CLOSED-LOOP STRESS TEST + NEGATIVE CONTROLS ==="
"$ROOT/build/omap_reflex_appliance_host"
set +e
"$ROOT/build/omap_reflex_appliance_host" --tamper-ctrl; RC_T=$?
"$ROOT/build/omap_reflex_appliance_host" --bad-cap-ctrl; RC_C=$?
set -e
echo "NEG_CONTROLS: tamper=$RC_T bad_cap=$RC_C"
test "$RC_T" -eq 61
test "$RC_C" -eq 21

if [ "$OS" = "Linux" ] && [ -x /usr/bin/qemu-system-aarch64 ] && [ -f /usr/share/AAVMF/AAVMF_CODE.fd ]; then
  echo "=== 4. WHOLE-BOOT SEALED OMAP01.EFI QEMU AARCH64 GATE ==="
  sh "$ROOT/qemu/run_omap01_efi_gate.sh"
fi

echo "=== GATE_RUNG3_OMAP01: ALL PASS ==="
