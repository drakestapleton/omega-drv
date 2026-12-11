#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/run_planetary_wire_reflex_b2.sh -- Phase B Step B2:
#   Live 10,000-frame authenticated OMTN01/OMBG01 physical wire reflex loop
#   from 6 continental GCP exits (:8080) + Raspberry Pi 5 hub (${HUB_LAN_IP}:9490 LAN)
#   into Spark's live 48-SM Blackwell GB10 VFIO reflex ring (/tmp/omega_vfio_reflex.shm)
#   with mounted OLLMSP02 policy + inline Aegis INV-1..9 + global FIPS SHA-256 flight-chain verification.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ACCT="${GCP_ACCOUNT:?set GCP_ACCOUNT}"
PROJ="${GCP_PROJECT:?set GCP_PROJECT}"
HUB_LAN_IP="${HUB_LAN_IP:?set HUB_LAN_IP}"
BR_A64="$ROOT/build/omap_wire_bridge-a64linux"
BR_X86="$ROOT/build/omap_wire_bridge-x86linux"
WORK="$ROOT/build/wire_b2"
mkdir -p "$WORK"

VMS=(headscale-exit-or omega-exit-ca omega-exit-eu omega-exit-jp omega-exit-au omega-exit-br)
ZONES=(us-west1-b northamerica-northeast1-a europe-west4-a asia-northeast1-a australia-southeast1-a southamerica-east1-a)
IFS=' ' read -r -a PUB_IPS <<< "${OMAP_EXIT_IPS:?set OMAP_EXIT_IPS (6 space-separated exit hosts/IPs)}"
ALL7_VMS=(privacyvpn headscale-exit-or omega-exit-ca omega-exit-eu omega-exit-jp omega-exit-au omega-exit-br)
ALL7_ZONES=(us-central1-c us-west1-b northamerica-northeast1-a europe-west4-a asia-northeast1-a australia-southeast1-a southamerica-east1-a)

echo "=== 1. GENERATE & STAGE 9,000 CONTINENTAL OMTN01/OMBG01 FRAMES ACROSS ALL 6 GCP EXITS + 1,000 ON PI 5 HUB ==="
ssh -o ConnectTimeout=8 hub 'pkill -x omap_wire_bridg 2>/dev/null || true'
scp -q "$BR_A64" spark:/tmp/omap_wire_bridge.tmp
ssh -o ConnectTimeout=8 spark 'chmod +x /tmp/omap_wire_bridge.tmp && mv -f /tmp/omap_wire_bridge.tmp /tmp/omap_wire_bridge'
scp -q "$BR_A64" hub:/tmp/omap_wire_bridge.tmp
ssh -o ConnectTimeout=8 hub "chmod +x /tmp/omap_wire_bridge.tmp && mv -f /tmp/omap_wire_bridge.tmp /tmp/omap_wire_bridge && /tmp/omap_wire_bridge emit-stream 0 1000 /tmp/lan_pi5.ombg"

pids=()
for i in 0 1 2 3 4 5; do
  vm="${VMS[$i]}"; zone="${ZONES[$i]}"
  rid_a=$((i * 2 + 1))
  rid_b=$((i * 2 + 2))
  (
    gcloud --account="$ACCT" --project="$PROJ" compute scp --zone="$zone" --quiet "$BR_X86" "${vm}:/tmp/omap_wire_bridge"
    gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$zone" --quiet --command="
      chmod +x /tmp/omap_wire_bridge
      /tmp/omap_wire_bridge emit-stream $rid_a 750 /tmp/s${rid_a}.ombg
      /tmp/omap_wire_bridge emit-stream $rid_b 750 /tmp/s${rid_b}.ombg
      sudo mkdir -p /var/www/interplane-mirror/omap
      sudo mv -f /tmp/s${rid_a}.ombg /tmp/s${rid_b}.ombg /var/www/interplane-mirror/omap/
    "
  ) &
  pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done

echo "=== 2. START LIVE PURE-OM-2 TCP STREAM SERVER ON PI 5 HUB (${HUB_LAN_IP}:9490) ==="
ssh -o ConnectTimeout=8 hub "pkill -x omap_wire_bridg 2>/dev/null || true; setsid -f /tmp/omap_wire_bridge serve-lan ${HUB_LAN_IP} 9490 /tmp/lan_pi5.ombg >/tmp/pi5_wire.log 2>&1 </dev/null; sleep 0.3; pgrep -a omap_wire_bridg"

echo "=== 3. CLAIM BOARD.md & EXECUTE LIVE 10,000-FRAME 5-CONTINENT + LAN -> GB10 VFIO REFLEX RING ON SPARK ==="
ARGS="tcp:${HUB_LAN_IP}:9490"
for i in 0 1 2 3 4 5; do
  pub="${PUB_IPS[$i]}"
  rid_a=$((i * 2 + 1))
  rid_b=$((i * 2 + 2))
  ARGS="$ARGS http:${pub}:8080:/omap/s${rid_a}.ombg http:${pub}:8080:/omap/s${rid_b}.ombg"
done

ssh -o ConnectTimeout=8 spark "bash -euo pipefail -c '
chmod +x /tmp/omap_wire_bridge
BOARD=\$HOME/handoffs/BOARD.md
SP2=\$HOME/work/omega_principia_1/rung1/run4h_v2/sp2/om2_systems_v2.sp2
PID_PRE=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
PID_PRE=\${PID_PRE:-0}
NV_PRE=\$(lsmod | grep -c \"^nvidia\" || true)
DMESG_BASE=\$(sudo -n dmesg | wc -l)
test \"\$DMESG_BASE\" -gt 0
XID_PRE=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
XID_PRE=\${XID_PRE:-0}
echo \"\$(date -u +%FT%TZ) | CLAIM | rung3-b2-planetary-wire-gb10 | ~15s live 48-SM GB10 VFIO v6 reflex ring: 10000 OMTN01/OMBG01 frames from 6 continental GCP exits + Pi 5 LAN + OLLMSP02 policy + inline Aegis INV-1..9; PID_PRE=\$PID_PRE\" >> \"\$BOARD\"

RC=1
cleanup_b2() {
  PID_POST=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
  PID_POST=\${PID_POST:-0}
  NV_POST=\$(lsmod | grep -c \"^nvidia\" || true)
  XID_POST=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
  XID_POST=\${XID_POST:-0}
  XID_DELTA=\$((XID_POST - XID_PRE))
  SCOPE=FAIL
  if [ \"\$RC\" -eq 0 ] && [ \"\$XID_DELTA\" -eq 0 ] && [ \"\$NV_POST\" -eq 0 ]; then
    SCOPE=MICROKERNEL_SASS_PASS
  fi
  echo \"\$(date -u +%FT%TZ) | RELEASE | rung3-b2-planetary-wire-gb10 | 10000-frame planetary+LAN GB10 VFIO reflex complete (rc=\$RC). PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA scope=\$SCOPE\" >> \"\$BOARD\"
  echo \"TELEMETRY PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA DMESG_BASE=\$DMESG_BASE\"
}
trap cleanup_b2 EXIT

set +e
taskset -c 19 /tmp/omap_wire_bridge bridge-gb10 \"\$SP2\" /tmp/planetary_chain.bin $ARGS
RC=\$?
set -e
echo \"BRIDGE_EXACT_RC=\$RC\"
test \"\$RC\" -eq 0
'"

scp -q spark:/tmp/planetary_chain.bin "$WORK/planetary_chain.bin"
CHAIN_SHA="$(shasum -a 256 "$WORK/planetary_chain.bin" | awk '{print $1}')"
echo "PLANETARY_CHAIN_SHA256=$CHAIN_SHA"

echo "=== 4. FOLD & VERIFY FIPS SHA-256 FLIGHT CHAIN GLOBALLY ON PI 5 HUB + ALL 7 GCP REGIONS (+ 1-BIT TAMPER rc=61) ==="
scp -q "$WORK/planetary_chain.bin" hub:/tmp/planetary_chain.bin
ssh -o ConnectTimeout=8 hub 'bash -euo pipefail -c "
  /tmp/omap_wire_bridge verify-chain /tmp/planetary_chain.bin
  cp /tmp/planetary_chain.bin /tmp/tamp_chain.bin
  printf \"\\377\" | dd of=/tmp/tamp_chain.bin bs=1 seek=70 count=1 conv=notrunc 2>/dev/null
  set +e; /tmp/omap_wire_bridge verify-chain /tmp/tamp_chain.bin; trc=\$?; set -e
  echo \"PI5_CHAIN_VERIFY_OK tamper_rc=\$trc\"
  rm -f /tmp/omap_wire_bridge /tmp/lan_pi5.ombg /tmp/planetary_chain.bin /tmp/tamp_chain.bin /tmp/pi5_wire.log
  test \$trc -eq 61
"'

pids=()
tmpv="$(mktemp -d /tmp/b2_ver.XXXXXX)"
for i in 0 1 2 3 4 5 6; do
  vm="${ALL7_VMS[$i]}"; zone="${ALL7_ZONES[$i]}"
  (
    if [ "$i" -eq 0 ]; then
      gcloud --account="$ACCT" --project="$PROJ" compute scp --zone="$zone" --quiet "$BR_X86" "${vm}:/tmp/omap_wire_bridge"
    fi
    gcloud --account="$ACCT" --project="$PROJ" compute scp --zone="$zone" --quiet "$WORK/planetary_chain.bin" "${vm}:/tmp/planetary_chain.bin"
    out="$(gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$zone" --quiet --command="
      chmod +x /tmp/omap_wire_bridge
      vok=\$(/tmp/omap_wire_bridge verify-chain /tmp/planetary_chain.bin)
      cp /tmp/planetary_chain.bin /tmp/tamp_chain.bin
      printf '\\377' | dd of=/tmp/tamp_chain.bin bs=1 seek=70 count=1 conv=notrunc 2>/dev/null
      set +e; /tmp/omap_wire_bridge verify-chain /tmp/tamp_chain.bin >/dev/null; trc=\$?; set -e
      rm -f /tmp/omap_wire_bridge /tmp/planetary_chain.bin /tmp/tamp_chain.bin
      if [ $i -ge 1 ]; then
        svcs=\$(systemctl is-active omega-droid omega-exit omega-forge-mirror omega-wormhole | paste -sd, -)
        echo \"CHAIN_VERIFY $vm ($zone) [\$vok] tamper_rc=\$trc svcs=\$svcs\"
      else
        echo \"CHAIN_VERIFY $vm ($zone) [\$vok] tamper_rc=\$trc\"
      fi
      test \"\$trc\" -eq 61
    ")"
    echo "$out" > "$tmpv/$i.txt"
  ) &
  pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
for i in 0 1 2 3 4 5 6; do cat "$tmpv/$i.txt"; done
rm -rf "$tmpv"
ssh -o ConnectTimeout=8 spark 'rm -f /tmp/omap_wire_bridge /tmp/planetary_chain.bin'

echo "=== PHASE_B2_PLANETARY_WIRE_GB10_COMPLETE: ALL PASS ==="
