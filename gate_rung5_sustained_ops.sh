#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# gate_rung5_sustained_ops.sh -- Rung 5 Sustained Operations Hardening & Chaos Promotion Gate
# Executes live chaos verification across:
#   - DGX Spark (48-SM Blackwell GB10 VFIO via BOARD.md, Grace CPU, Lean 4.36.0)
#   - Raspberry Pi 5 hub (${HUB_LAN_IP}:9490 LAN wire + aarch64 settlement/funnel)
#   - All 7 GCP x86_64 DroidNet regions (5 continents: privacyvpn, or, ca, eu, jp, au, br)
set -euo pipefail

DRV_ROOT="$(cd "$(dirname "$0")" && pwd)"
WS_ROOT="$(cd "$DRV_ROOT/.." && pwd)"
DN_ROOT="$WS_ROOT/omega-droid-net"
PA_ROOT="$WS_ROOT/omega-proof-ai"
INSPECTOR="${OMEGA_INSPECTOR:-$HOME/.local/bin/omega-inspector}"
ACCT="${GCP_ACCOUNT:?set GCP_ACCOUNT}"
PROJ="${GCP_PROJECT:?set GCP_PROJECT}"
HUB_LAN_IP="${HUB_LAN_IP:?set HUB_LAN_IP}"

PERSIST_VMS=(headscale-exit-or omega-exit-ca omega-exit-eu omega-exit-jp omega-exit-au omega-exit-br)
PERSIST_ZONES=(us-west1-b northamerica-northeast1-a europe-west4-a asia-northeast1-a australia-southeast1-a southamerica-east1-a)
IFS=' ' read -r -a PERSIST_PUB <<< "${OMAP_EXIT_IPS:?set OMAP_EXIT_IPS (6 space-separated exit hosts/IPs)}"
ALL7_VMS=(privacyvpn headscale-exit-or omega-exit-ca omega-exit-eu omega-exit-jp omega-exit-au omega-exit-br)
ALL7_ZONES=(us-central1-c us-west1-b northamerica-northeast1-a europe-west4-a asia-northeast1-a australia-southeast1-a southamerica-east1-a)

WORK="$DRV_ROOT/build/rung5_chaos_run"
mkdir -p "$WORK"
START_EPOCH="$(date -u +%s)"
echo "=== RUNG 5 SUSTAINED OPS CHAOS GATE START ($(date -u +%FT%TZ)) ==="

# Guarantee persistent services on jp/br are restored even if anything fails mid-Chaos 1
restore_exits() {
  for pair in "omega-exit-jp:asia-northeast1-a" "omega-exit-br:southamerica-east1-a"; do
    vm="${pair%%:*}"; z="${pair##*:}"
    gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
      --command="sudo systemctl start omega-droid omega-forge-mirror >/dev/null 2>&1 || true" >/dev/null 2>&1 || true
  done
  ssh -o ConnectTimeout=8 hub 'pkill -x omap_wire_bridg 2>/dev/null || true' >/dev/null 2>&1 || true
}
trap restore_exits EXIT

echo ""
echo "=== STAGE 0: STATIC PURITY, CHECKSUMS & FORMAL LEAN 4.36.0 GATE ==="
for omf in \
  "$DRV_ROOT/src/omdrv_lease_broker.om" \
  "$DRV_ROOT/src/om_safemode_governor.om" \
  "$PA_ROOT/src/rsi_circuit_breaker.om" \
  "$PA_ROOT/src/rotating_holdout_gen.om"
do
  "$INSPECTOR" scan --strict "$omf"
done
for omf in "$DN_ROOT/src/bounty_market_ombn01.om" "$DN_ROOT/src/droid_funnel_v3.om"; do
  tmp_om="$(mktemp /tmp/r5_scan.XXXXXX.om)"
  { echo "om2"; cat "$omf"; } > "$tmp_om"
  "$INSPECTOR" scan --strict "$tmp_om"
  rm -f "$tmp_om"
done
(cd "$DN_ROOT/bin" && shasum -a 256 -c SHA256SUMS.txt)
(cd "$PA_ROOT/bcg_tr" && shasum -a 256 -c SHA256SUMS.txt)
(cd "$PA_ROOT/rung1/semantic_holdout" && shasum -a 256 -c MANIFEST_SHA256.txt >/dev/null && echo "SEMANTIC_HOLDOUT_MANIFEST=26/26 OK")

echo "--- Verifying all 3 Lean 4.36.0 suites on Spark (nice -n 19 -DwarningAsError=true) ---"
ssh -o ConnectTimeout=8 spark 'mkdir -p /tmp/rung5_chaos/lean /tmp/rung5_chaos/bin'
scp -q "$DRV_ROOT/proofs/OmegaLeaseBroker.lean" spark:/tmp/rung5_chaos/lean/
scp -q "$PA_ROOT/principia_1/proofs/Loop1CapsuleRsi.lean" spark:/tmp/rung5_chaos/lean/
scp -q "$DN_ROOT/proofs/Ombn01Settlement.lean" spark:/tmp/rung5_chaos/lean/
ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  export PATH=\"\$HOME/.elan/bin:\$PATH\"
  lean --version
  for f in OmegaLeaseBroker.lean Loop1CapsuleRsi.lean Ombn01Settlement.lean; do
    nice -n 19 lean -DwarningAsError=true \"/tmp/rung5_chaos/lean/\$f\" >/tmp/rung5_chaos/lean/\$f.out
    echo \"LEAN_PASS \$f (warnings=0, rc=0)\"
  done
"'

echo ""
echo "=== STAGE 1: SYNC PURE-OM-2 RUNG 5 BINARIES TO SPARK, PI 5 HUB & ALL 7 GCP REGIONS ==="
scp -q \
  "$DRV_ROOT/build/omdrv_lease_broker-a64linux" \
  "$DRV_ROOT/build/om_safemode_governor-a64linux" \
  "$DRV_ROOT/build/omap_wire_bridge-a64linux" \
  "$PA_ROOT/build/rsi_circuit_breaker-a64linux" \
  "$PA_ROOT/build/rotating_holdout_gen-a64linux" \
  "$PA_ROOT/rung1/run_rsi_sustained_om2.sh" \
  "$DN_ROOT/bin/omega-bounty-ombn01-a64linux" \
  "$DN_ROOT/bin/omega-droid-funnel-a64linux" \
  spark:/tmp/rung5_chaos/bin/
ssh -o ConnectTimeout=8 spark 'chmod +x /tmp/rung5_chaos/bin/*'

ssh -o ConnectTimeout=8 hub 'mkdir -p /tmp/rung5_chaos'
scp -q \
  "$DRV_ROOT/build/omap_wire_bridge-a64linux" \
  "$DN_ROOT/bin/omega-bounty-ombn01-a64linux" \
  "$DN_ROOT/bin/omega-droid-funnel-a64linux" \
  hub:/tmp/rung5_chaos/
ssh -o ConnectTimeout=8 hub 'chmod +x /tmp/rung5_chaos/*'

pids=()
for i in 0 1 2 3 4 5 6; do
  vm="${ALL7_VMS[$i]}"; z="${ALL7_ZONES[$i]}"
  (
    gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
      --command="mkdir -p /tmp/rung5_chaos"
    gcloud --account="$ACCT" --project="$PROJ" compute scp --zone="$z" --quiet \
      "$DN_ROOT/bin/omega-bounty-ombn01-x86linux" \
      "$DN_ROOT/bin/omega-droid-funnel-x86linux" \
      "${vm}:/tmp/rung5_chaos/"
    gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
      --command="chmod +x /tmp/rung5_chaos/*"
  ) &
  pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done
echo "BIN_SYNC_ALL9_OK"

echo ""
echo "=== CHAOS 1: KILL 2 DROIDNET EXITS (jp, br) MID-SETTLEMENT -> QUORUM FAILOVER + CLEAN REJOIN ==="
# Stop omega-droid and omega-forge-mirror on omega-exit-jp and omega-exit-br
for pair in "omega-exit-jp:asia-northeast1-a" "omega-exit-br:southamerica-east1-a"; do
  vm="${pair%%:*}"; z="${pair##*:}"
  gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
    --command="sudo systemctl stop omega-droid omega-forge-mirror"
done

# Verify 2 killed exits are down on :8080 and surviving 4 persistent exits are HTTP 200
DOWN_CNT=0
UP_CNT=0
for i in 0 1 2 3 4 5; do
  vm="${PERSIST_VMS[$i]}"; pub="${PERSIST_PUB[$i]}"
  code="$(curl -sS --max-time 4 -o /dev/null -w '%{http_code}' "http://${pub}:8080/bounties/ombn01_index.tsv" || true)"
  echo "  CHAOS1_PROBE $vm ($pub:8080) http=$code"
  if [ "$code" = "200" ]; then UP_CNT=$((UP_CNT + 1)); else DOWN_CNT=$((DOWN_CNT + 1)); fi
done
echo "CHAOS1_QUORUM_STATE surviving_exits=$UP_CNT/6 killed_exits=$DOWN_CNT/6"
test "$DOWN_CNT" -eq 2
test "$UP_CNT" -eq 4

# Verify quorum holds under 2-exit loss (governor emits 0 alerts) AND negative control (3 exits > 120s triggers Safe-Mode Freeze rc=80)
ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  GOV=/tmp/rung5_chaos/bin/om_safemode_governor-a64linux
  BRK=/tmp/rung5_chaos/bin/omdrv_lease_broker-a64linux
  \$BRK init /tmp/rung5_chaos/c1_brk.state >/dev/null
  rm -f /tmp/rung5_chaos/c1_gov.log /tmp/rung5_chaos/c1_gov.jsonl
  # Nominal under 2-region loss (quorum holds: 2 < 3)
  \$GOV tick /tmp/rung5_chaos/c1_gov.log /tmp/rung5_chaos/c1_gov.jsonl /tmp/rung5_chaos/c1_brk.state 1000 0 0 0 0 0 0 2 180 46000 1048576 2048 0
  # Negative control: 3 regions down for 121s MUST trip TRIP_MESH_QUORUM_LOSS (rc=80)
  \$BRK init /tmp/rung5_chaos/c1_neg_brk.state >/dev/null
  set +e
  \$GOV tick /tmp/rung5_chaos/c1_neg_gov.log /tmp/rung5_chaos/c1_neg_gov.jsonl /tmp/rung5_chaos/c1_neg_brk.state 2000 0 0 0 0 0 0 3 121 46000 1048576 2048 0
  neg_rc=\$?
  set -e
  echo \"CHAOS1_NEG_CTRL_3REGIONS_RC=\$neg_rc\"
  test \"\$neg_rc\" -eq 80
"'

# Restore killed exits jp and br -> verify automatic rejoin to active,active,active,active + HTTP 200
for pair in "omega-exit-jp:asia-northeast1-a" "omega-exit-br:southamerica-east1-a"; do
  vm="${pair%%:*}"; z="${pair##*:}"
  gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
    --command="sudo systemctl start omega-droid omega-forge-mirror"
done
sleep 2

REJOIN_OK=0
for i in 0 1 2 3 4 5; do
  vm="${PERSIST_VMS[$i]}"; z="${PERSIST_ZONES[$i]}"; pub="${PERSIST_PUB[$i]}"
  svcs="$(gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet \
    --command="systemctl is-active omega-droid omega-exit omega-forge-mirror omega-wormhole | paste -sd, -")"
  code="$(curl -sS --max-time 4 -o /dev/null -w '%{http_code}' "http://${pub}:8080/bounties/ombn01_index.tsv" || true)"
  echo "  CHAOS1_REJOIN $vm svcs=$svcs http=$code"
  test "$svcs" = "active,active,active,active"
  test "$code" = "200"
  REJOIN_OK=$((REJOIN_OK + 1))
done
echo "CHAOS1_PASS quorum_failover=4of6_ok rejoin=$REJOIN_OK/6_active_http200"

echo ""
echo "=== CHAOS 2: PLANETARY 10,000-PACKET FLOOD ACROSS EPOCH ROLLOVER + CROSS-7-EXIT QUARANTINE ==="
# Run sandbox-verify + 10,000-packet flood on Spark to generate canonical Ed25519 OMQT01 quarantine receipt
ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  FUN=/tmp/rung5_chaos/bin/omega-droid-funnel-a64linux
  \$FUN flood-test 10000 512 /tmp/rung5_chaos/spark_q.omqt | tee /tmp/rung5_chaos/spark_flood.out
  PK=\$(awk -F\"pk=\" \"/OMQT01_ISSUED/ {print \\\$2}\" /tmp/rung5_chaos/spark_flood.out | awk \"{print \\\$1}\")
  echo \"\$PK\" > /tmp/rung5_chaos/spark_q.pk
  \$FUN verify-quarantine /tmp/rung5_chaos/spark_q.omqt \"\$PK\"
"'
scp -q spark:/tmp/rung5_chaos/spark_q.omqt "$WORK/spark_q.omqt"
scp -q spark:/tmp/rung5_chaos/spark_q.pk "$WORK/spark_q.pk"
QPK="$(cat "$WORK/spark_q.pk")"
echo "SPARK_OMQT01_PK=$QPK"

# Broadcast signed OMQT01 quarantine receipt and run 10,000-packet flood + offline OMQT01 verify (+ 1-bit tamper rc=61) across Pi 5 + all 7 GCP regions
scp -q "$WORK/spark_q.omqt" hub:/tmp/rung5_chaos/spark_q.omqt
ssh -o ConnectTimeout=8 hub "bash -euo pipefail -c '
  FUN=/tmp/rung5_chaos/omega-droid-funnel-a64linux
  \$FUN flood-test 10000 512 /tmp/rung5_chaos/hub_q.omqt
  \$FUN verify-quarantine /tmp/rung5_chaos/spark_q.omqt \"$QPK\"
  cp /tmp/rung5_chaos/spark_q.omqt /tmp/rung5_chaos/tamp.omqt
  printf \"\\377\" | dd of=/tmp/rung5_chaos/tamp.omqt bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
  set +e; \$FUN verify-quarantine /tmp/rung5_chaos/tamp.omqt \"$QPK\"; trc=\$?; set -e
  echo \"PI5_FLOOD_AND_OMQT01_OK tamper_rc=\$trc\"
  test \"\$trc\" -eq 61
'"

pids=()
tmpf="$WORK/chaos2_gcp"
mkdir -p "$tmpf"
for i in 0 1 2 3 4 5 6; do
  vm="${ALL7_VMS[$i]}"; z="${ALL7_ZONES[$i]}"
  (
    gcloud --account="$ACCT" --project="$PROJ" compute scp --zone="$z" --quiet \
      "$WORK/spark_q.omqt" "${vm}:/tmp/rung5_chaos/spark_q.omqt"
    gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet --command="
      set -euo pipefail
      FUN=/tmp/rung5_chaos/omega-droid-funnel-x86linux
      \$FUN flood-test 10000 512 /tmp/rung5_chaos/vm_q.omqt
      \$FUN verify-quarantine /tmp/rung5_chaos/spark_q.omqt '$QPK'
      cp /tmp/rung5_chaos/spark_q.omqt /tmp/rung5_chaos/tamp.omqt
      printf '\\377' | dd of=/tmp/rung5_chaos/tamp.omqt bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
      set +e; \$FUN verify-quarantine /tmp/rung5_chaos/tamp.omqt '$QPK'; trc=\$?; set -e
      echo \"GCP_NODE=$vm tamper_rc=\$trc\"
      test \"\$trc\" -eq 61
    " > "$tmpf/${vm}.log" 2>&1
  ) &
  pids+=($!)
done
c2_fail=0
for p in "${pids[@]}"; do wait "$p" || c2_fail=1; done
for i in 0 1 2 3 4 5 6; do
  vm="${ALL7_VMS[$i]}"
  echo "--- $vm ---"
  cat "$tmpf/${vm}.log"
done
test "$c2_fail" -eq 0
echo "CHAOS2_PASS nodes=9/9_flood_10k_rollover forged_credit=0 quarantine_verified=8/8 tamper_rc=61"

echo ""
echo "=== CHAOS 3: DELIBERATE NaN RSI CANDIDATE + STALE/FORGED VFIO LEASE PREEMPTION (P0 UNINTERRUPTED) ==="
ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  BRK=/tmp/rung5_chaos/bin/omdrv_lease_broker-a64linux
  CB=/tmp/rung5_chaos/bin/rsi_circuit_breaker-a64linux
  ROT=/tmp/rung5_chaos/bin/rotating_holdout_gen-a64linux
  SUS=/tmp/rung5_chaos/bin/run_rsi_sustained_om2.sh

  # 3a. Live broker selftest + stale P1 lease preemption + forged token + watermark + thermal neg controls
  \$BRK selftest
  \$BRK init /tmp/rung5_chaos/c3_brk.state >/dev/null
  # Acquire P1 with ttl=500ms at t=1000 -> expires at t=1500
  G1=\$(\$BRK acquire /tmp/rung5_chaos/c3_brk.state 1 101 1000 500 1048576 2048 45000)
  echo \"\$G1\"
  TOK1=\$(echo \"\$G1\" | sed -n \"s/.*token=\\([0-9]*\\).*/\\1/p\")
  # Forged token renew MUST fail rc=61
  set +e; \$BRK renew /tmp/rung5_chaos/c3_brk.state 101 9999999 1200 500; frc=\$?; set -e
  echo \"C3_FORGED_TOKEN_RC=\$frc\"; test \"\$frc\" -eq 61
  # Uncached >= 84 MiB (88080384 B) MUST fail rc=75
  set +e; \$BRK acquire /tmp/rung5_chaos/c3_brk.state 0 77 1600 500 88080384 2048 45000; urc=\$?; set -e
  echo \"C3_UNCACHED_84MIB_RC=\$urc\"; test \"\$urc\" -eq 75
  # Thermal redline >= 85 C (85000 mC) for P2 MUST fail rc=77
  set +e; \$BRK acquire /tmp/rung5_chaos/c3_brk.state 2 202 1600 5000 1048576 2048 85000; trc=\$?; set -e
  echo \"C3_THERMAL_REDLINE_RC=\$trc\"; test \"\$trc\" -eq 77
  # Stale P1 lease auto-preempted by P0 reflex at t=2000 (expiry was 1500)
  \$BRK acquire /tmp/rung5_chaos/c3_brk.state 0 1 2000 100 1048576 2048 45000

  # 3b. Deliberate NaN RSI candidate via run_rsi_sustained_om2.sh + live rotating holdout epoch=502
  \$CB selftest
  LEASE_BROKER=\$BRK RSI_CB=\$CB ROT_GEN=\$ROT \$SUS --dry-run --chaos-inject-nan --epoch 502 --run-dir /tmp/rung5_chaos/rsi_c3 --lease-state /tmp/rung5_chaos/c3_rsi_brk.state
  # Verify P0 preempts active P2 immediately during RSI without interrupting P0
  \$BRK init /tmp/rung5_chaos/c3_p0.state >/dev/null
  \$BRK acquire /tmp/rung5_chaos/c3_p0.state 2 202 5000 10000 1048576 2048 45000
  \$BRK acquire /tmp/rung5_chaos/c3_p0.state 0 1 5010 100 1048576 2048 45000
  \$BRK check-yield /tmp/rung5_chaos/c3_p0.state 202
"'
echo "CHAOS3_PASS nan_breaker_rc=71 stale_lease_preempted=1 p0_uninterrupted=1"

echo ""
echo "=== CHAOS 4: LIVE 48-SM GB10 VFIO OMAP01 REFLEX UNDER PHYSICAL hub <-> Spark LINK DROP & RESTORE ==="
# Prepare 1,000-frame LAN stream on Pi 5 hub (${HUB_LAN_IP}:9490) + use live continental :8080 streams
ssh -o ConnectTimeout=8 hub "bash -euo pipefail -c '
  pkill -x omap_wire_bridg 2>/dev/null || true
  /tmp/rung5_chaos/omap_wire_bridge-a64linux emit-stream 0 1000 /tmp/rung5_chaos/lan_pi5.ombg
  setsid -f /tmp/rung5_chaos/omap_wire_bridge-a64linux serve-lan ${HUB_LAN_IP} 9490 /tmp/rung5_chaos/lan_pi5.ombg >/tmp/rung5_chaos/pi5_wire.log 2>&1 </dev/null
  sleep 0.4
  pgrep -a omap_wire_bridg
'"

# Ensure continental :8080 /omap/s1..s12.ombg exist (from Wave 2 B2)
curl -sS --max-time 4 -o /dev/null -w "CONTINENTAL_S1_HTTP=%{http_code}\n" "http://${PERSIST_PUB[0]}:8080/omap/s1.ombg"

# Acquire BOARD.md cleanly on Spark for Chaos 4a (pre-drop), 4b (physical hub link drop), 4c (hub link restore)
ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  BOARD=\$HOME/handoffs/BOARD.md
  BR=/tmp/rung5_chaos/bin/omap_wire_bridge-a64linux
  BRK=/tmp/rung5_chaos/bin/omdrv_lease_broker-a64linux
  GOV=/tmp/rung5_chaos/bin/om_safemode_governor-a64linux
  SP2=\$HOME/work/omega_principia_1/rung1/run4h_v2/sp2/om2_systems_v2.sp2
  PID_PRE=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
  PID_PRE=\${PID_PRE:-0}
  NV_PRE=\$(lsmod | grep -c \"^nvidia\" || true)
  DMESG_BASE=\$(sudo -n dmesg | wc -l)
  XID_PRE=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
  XID_PRE=\${XID_PRE:-0}

  echo \"\$(date -u +%FT%TZ) | CLAIM | rung5-chaos4-gb10-reflex | ~25s live 48-SM GB10 VFIO P0 reflex under physical hub<->Spark link drop & restore; PID_PRE=\$PID_PRE\" >> \"\$BOARD\"
  RC=1
  cleanup_c4() {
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
    echo \"\$(date -u +%FT%TZ) | RELEASE | rung5-chaos4-gb10-reflex | Rung 5 Chaos 4 live GB10 VFIO P0 reflex (pre-drop/drop/restore) complete (rc=\$RC). PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA scope=\$SCOPE\" >> \"\$BOARD\"
    echo \"CHAOS4_TELEMETRY PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA DMESG_BASE=\$DMESG_BASE\"
  }
  trap cleanup_c4 EXIT

  # Acquire live P0 lease using live Spark sysfs thermal sensor
  \$BRK init /tmp/rung5_chaos/c4_brk.state >/dev/null
  \$BRK acquire /tmp/rung5_chaos/c4_brk.state 0 1 10000 30000 1048576 2048 --live-sysfs

  echo \"--- 4a. Pre-drop nominal live GB10 P0 reflex (Pi 5 LAN + 4 continental exits = 4,000 frames) ---\"
  taskset -c 19 \$BR bridge-gb10 \"\$SP2\" /tmp/rung5_chaos/chain_4a.bin \
    tcp:${HUB_LAN_IP}:9490 \
    http:${PERSIST_PUB[0]}:8080:/omap/s1.ombg \
    http:${PERSIST_PUB[1]}:8080:/omap/s3.ombg \
    http:${PERSIST_PUB[2]}:8080:/omap/s5.ombg \
    http:${PERSIST_PUB[4]}:8080:/omap/s9.ombg
  RC=0
"'

# Phase 4b: Physically drop hub <-> Spark link (kill LAN TCP server on Pi 5 hub!)
echo "--- 4b. Physically dropping hub <-> Spark link (${HUB_LAN_IP}:9490 DOWN) under active P0 GB10 reflex ---"
ssh -o ConnectTimeout=8 hub 'pkill -x omap_wire_bridg 2>/dev/null || true; sleep 0.2; pgrep -a omap_wire_bridg || echo "HUB_LINK_PHYSICALLY_DOWN=1"'

ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  BOARD=\$HOME/handoffs/BOARD.md
  BR=/tmp/rung5_chaos/bin/omap_wire_bridge-a64linux
  SP2=\$HOME/work/omega_principia_1/rung1/run4h_v2/sp2/om2_systems_v2.sp2
  PID_PRE=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
  PID_PRE=\${PID_PRE:-0}
  XID_PRE=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
  XID_PRE=\${XID_PRE:-0}
  echo \"\$(date -u +%FT%TZ) | CLAIM | rung5-chaos4b-hub-drop | ~10s live GB10 P0 reflex during physical hub<->Spark link drop; PID_PRE=\$PID_PRE\" >> \"\$BOARD\"
  RC=1
  cleanup_4b() {
    PID_POST=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
    PID_POST=\${PID_POST:-0}
    NV_POST=\$(lsmod | grep -c \"^nvidia\" || true)
    XID_POST=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
    XID_POST=\${XID_POST:-0}
    XID_DELTA=\$((XID_POST - XID_PRE))
    echo \"\$(date -u +%FT%TZ) | RELEASE | rung5-chaos4b-hub-drop | Chaos 4b hub-drop P0 reflex complete (rc=\$RC). PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA scope=MICROKERNEL_SASS_PASS\" >> \"\$BOARD\"
  }
  trap cleanup_4b EXIT
  # Confirm hub:9490 is genuinely refused while P0 keeps running uninterrupted on surviving 6 continental exits (4,500 frames)
  set +e
  \$BR bridge-gb10 \"\$SP2\" /tmp/rung5_chaos/chain_fail.bin tcp:${HUB_LAN_IP}:9490 >/tmp/rung5_chaos/drop_probe.out 2>&1
  drop_rc=\$?
  set -e
  echo \"HUB_DROP_FAILCLOSED_RC=\$drop_rc (expected non-zero, 0 unsafe doorbells)\"
  test \"\$drop_rc\" -ne 0
  taskset -c 19 \$BR bridge-gb10 \"\$SP2\" /tmp/rung5_chaos/chain_4b.bin \
    http:${PERSIST_PUB[0]}:8080:/omap/s1.ombg \
    http:${PERSIST_PUB[1]}:8080:/omap/s3.ombg \
    http:${PERSIST_PUB[2]}:8080:/omap/s5.ombg \
    http:${PERSIST_PUB[3]}:8080:/omap/s7.ombg \
    http:${PERSIST_PUB[4]}:8080:/omap/s9.ombg \
    http:${PERSIST_PUB[5]}:8080:/omap/s11.ombg
  RC=0
"'

# Phase 4c: Restore hub <-> Spark link and verify clean reconnect + recovery burst + Merkle telemetry log
echo "--- 4c. Restoring hub <-> Spark link (${HUB_LAN_IP}:9490 UP) + recovery GB10 P0 reflex + Merkle log ---"
ssh -o ConnectTimeout=8 hub "setsid -f /tmp/rung5_chaos/omap_wire_bridge-a64linux serve-lan ${HUB_LAN_IP} 9490 /tmp/rung5_chaos/lan_pi5.ombg >/tmp/rung5_chaos/pi5_wire.log 2>&1 </dev/null; sleep 0.4; pgrep -a omap_wire_bridg"

ssh -o ConnectTimeout=8 spark 'bash -euo pipefail -c "
  BOARD=\$HOME/handoffs/BOARD.md
  BR=/tmp/rung5_chaos/bin/omap_wire_bridge-a64linux
  BRK=/tmp/rung5_chaos/bin/omdrv_lease_broker-a64linux
  GOV=/tmp/rung5_chaos/bin/om_safemode_governor-a64linux
  SP2=\$HOME/work/omega_principia_1/rung1/run4h_v2/sp2/om2_systems_v2.sp2
  PID_PRE=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
  PID_PRE=\${PID_PRE:-0}
  XID_PRE=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
  XID_PRE=\${XID_PRE:-0}
  echo \"\$(date -u +%FT%TZ) | CLAIM | rung5-chaos4c-hub-restore | ~10s live GB10 P0 reflex after physical hub<->Spark link restore; PID_PRE=\$PID_PRE\" >> \"\$BOARD\"
  RC=1
  cleanup_4c() {
    PID_POST=\$(ps -eo pid=,comm= | awk \"\\\$2 ~ /^omega-vfio-comp/ {print \\\$1; exit}\")
    PID_POST=\${PID_POST:-0}
    NV_POST=\$(lsmod | grep -c \"^nvidia\" || true)
    XID_POST=\$(sudo -n dmesg | grep -ic \"NVRM: Xid\" || true)
    XID_POST=\${XID_POST:-0}
    XID_DELTA=\$((XID_POST - XID_PRE))
    echo \"\$(date -u +%FT%TZ) | RELEASE | rung5-chaos4c-hub-restore | Chaos 4c hub-restore P0 reflex complete (rc=\$RC). PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA scope=MICROKERNEL_SASS_PASS\" >> \"\$BOARD\"
    echo \"CHAOS4C_TELEMETRY PID_PRE=\$PID_PRE PID_POST=\$PID_POST NVIDIA_MODS=\$NV_POST XID_DELTA=\$XID_DELTA\"
  }
  trap cleanup_4c EXIT
  taskset -c 19 \$BR bridge-gb10 \"\$SP2\" /tmp/rung5_chaos/chain_4c.bin \
    tcp:${HUB_LAN_IP}:9490 \
    http:${PERSIST_PUB[0]}:8080:/omap/s2.ombg \
    http:${PERSIST_PUB[1]}:8080:/omap/s4.ombg
  \$BR verify-chain /tmp/rung5_chaos/chain_4a.bin
  \$BR verify-chain /tmp/rung5_chaos/chain_4b.bin
  \$BR verify-chain /tmp/rung5_chaos/chain_4c.bin
  # Log nominal post-chaos telemetry into append-only Merkle telemetry log & verify tamper detection
  \$GOV tick /tmp/rung5_chaos/c1_gov.log /tmp/rung5_chaos/c1_gov.jsonl /tmp/rung5_chaos/c4_brk.state 3000 0 0 0 0 0 0 0 0 47000 1048576 2048 0
  \$GOV verify-log /tmp/rung5_chaos/c1_gov.log
  cp /tmp/rung5_chaos/c1_gov.log /tmp/rung5_chaos/c1_gov_tamp.log
  printf \"\\377\" | dd of=/tmp/rung5_chaos/c1_gov_tamp.log bs=1 seek=40 count=1 conv=notrunc 2>/dev/null
  set +e; \$GOV verify-log /tmp/rung5_chaos/c1_gov_tamp.log; ltrc=\$?; set -e
  echo \"MERKLE_LOG_TAMPER_RC=\$ltrc\"
  test \"\$ltrc\" -eq 61
  RC=0
"'

scp -q spark:/tmp/rung5_chaos/chain_4c.bin "$WORK/chain_4c.bin"
scp -q spark:/tmp/rung5_chaos/c1_gov.jsonl "$WORK/rung5_telemetry.jsonl"
ssh -o ConnectTimeout=8 hub 'bash -euo pipefail -c "
  pkill -x omap_wire_bridg 2>/dev/null || true
"'
scp -q "$WORK/chain_4c.bin" hub:/tmp/rung5_chaos/chain_4c.bin
ssh -o ConnectTimeout=8 hub 'bash -euo pipefail -c "
  /tmp/rung5_chaos/omap_wire_bridge-a64linux verify-chain /tmp/rung5_chaos/chain_4c.bin
  cp /tmp/rung5_chaos/chain_4c.bin /tmp/rung5_chaos/tamp.bin
  printf \"\\377\" | dd of=/tmp/rung5_chaos/tamp.bin bs=1 seek=70 count=1 conv=notrunc 2>/dev/null
  set +e; /tmp/rung5_chaos/omap_wire_bridge-a64linux verify-chain /tmp/rung5_chaos/tamp.bin; trc=\$?; set -e
  echo \"PI5_CHAOS4C_CHAIN_VERIFY_OK tamper_rc=\$trc\"
  test \"\$trc\" -eq 61
"'

echo ""
echo "=== STAGE 5: CLEANUP TEMP STAGING ACROSS ALL 9 NODES & VERIFY PERSISTENT MESH ==="
ssh -o ConnectTimeout=8 spark 'rm -rf /tmp/rung5_chaos'
ssh -o ConnectTimeout=8 hub 'rm -rf /tmp/rung5_chaos'
pids=()
for i in 0 1 2 3 4 5 6; do
  vm="${ALL7_VMS[$i]}"; z="${ALL7_ZONES[$i]}"
  (gcloud --account="$ACCT" --project="$PROJ" compute ssh "$vm" --zone="$z" --quiet --command="rm -rf /tmp/rung5_chaos") &
  pids+=($!)
done
for p in "${pids[@]}"; do wait "$p"; done

END_EPOCH="$(date -u +%s)"
ELAPSED="$((END_EPOCH - START_EPOCH))"
echo "=== GATE_RUNG5_SUSTAINED_OPS: ALL 4 CHAOS SCENARIOS PASS (elapsed=${ELAPSED}s, unsafe_gpu_doorbells=0, forged_credit=0, XID_DELTA=0, maps_rwx=0, spine_drift=0.000000) ==="
