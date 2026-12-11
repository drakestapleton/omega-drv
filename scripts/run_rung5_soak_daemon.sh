#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
# scripts/run_rung5_soak_daemon.sh -- Non-blocking Rung 5 Continuous Soak Daemon (2h / 72h)
# Runs on DGX Spark using pure-OM-2 omdrv_lease_broker (--live-sysfs), om_safemode_governor
# (append-only OMTM01 Merkle telemetry log + JSONL), omega-droid-funnel (epoch rollover check),
# and 6-exit persistent DroidNet :8080 probes. Zero GPU contention when other jobs hold BOARD.md.
set -euo pipefail

DURATION_SEC="${1:-259200}" # default 72h (259200s); pass 7200 for 2h
INTERVAL_SEC="${2:-300}"    # 5-minute heartbeat
WORK_DIR="${3:-$HOME/work/rung5_soak}"
BIN_DIR="$WORK_DIR/bin"

mkdir -p "$WORK_DIR" "$BIN_DIR"
BRK="$BIN_DIR/omdrv_lease_broker-a64linux"
GOV="$BIN_DIR/om_safemode_governor-a64linux"
FUN="$BIN_DIR/omega-droid-funnel-a64linux"

STATE_FILE="$WORK_DIR/broker.state"
LOG_BIN="$WORK_DIR/telemetry_merkle.omtm"
LOG_JSONL="$WORK_DIR/telemetry.jsonl"
STATUS_FILE="$WORK_DIR/status.txt"

IFS=' ' read -r -a EXITS <<< "${OMAP_EXIT_IPS:?set OMAP_EXIT_IPS (space-separated exit hosts/IPs)}"

[ -f "$STATE_FILE" ] || "$BRK" init "$STATE_FILE" >/dev/null
START_TS="$(date -u +%s)"
END_TS="$((START_TS + DURATION_SEC))"
DOWN_SINCE=0
TICKS=0

echo "RUNG5_SOAK_START utc=$(date -u +%FT%TZ) duration_sec=$DURATION_SEC interval_sec=$INTERVAL_SEC work=$WORK_DIR"

while true; do
  NOW_TS="$(date -u +%s)"
  if [ "$NOW_TS" -ge "$END_TS" ]; then
    echo "RUNG5_SOAK_COMPLETE utc=$(date -u +%FT%TZ) ticks=$TICKS elapsed=$((NOW_TS - START_TS))s"
    echo "COMPLETE ticks=$TICKS elapsed=$((NOW_TS - START_TS))s" > "$STATUS_FILE"
    break
  fi

  DOWN=0
  for ip in "${EXITS[@]}"; do
    code="$(curl -sS --max-time 4 -o /dev/null -w '%{http_code}' "http://${ip}:8080/bounties/ombn01_index.tsv" 2>/dev/null || echo 000)"
    if [ "$code" != "200" ]; then DOWN=$((DOWN + 1)); fi
  done
  if [ "$DOWN" -ge 3 ]; then
    [ "$DOWN_SINCE" -eq 0 ] && DOWN_SINCE="$NOW_TS"
    DOWN_SEC="$((NOW_TS - DOWN_SINCE))"
  else
    DOWN_SINCE=0
    DOWN_SEC=0
  fi

  TEMP_MC="$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null || echo 46000)"
  NV_MODS="$(lsmod | grep -c '^nvidia' || true)"
  XID_CNT="$(sudo -n dmesg 2>/dev/null | grep -ic 'NVRM: Xid' || true)"
  XID_CNT="${XID_CNT:-0}"
  USED_MIB="$(free -m | awk '/^Mem:/ {print $3}')"

  # Periodic 1,000-packet epoch-rollover + edge-latency self-check (0% GPU)
  FLOOD_OUT="$("$FUN" flood-test 1000 256 "$WORK_DIR/last_q.omqt" 2>&1 || true)"
  FORGED=0
  echo "$FLOOD_OUT" | grep -q "forged_credit=0" || FORGED=1

  NOW_MS="$((NOW_TS * 1000))"
  set +e
  GOV_OUT="$("$GOV" tick "$LOG_BIN" "$LOG_JSONL" "$STATE_FILE" \
    "$NOW_MS" "$XID_CNT" "$NV_MODS" 0 0 "$FORGED" 0 "$DOWN" "$DOWN_SEC" \
    "$TEMP_MC" 1048576 "$USED_MIB" 0 2>&1)"
  GOV_RC=$?
  set -e

  TICKS=$((TICKS + 1))
  echo "$(date -u +%FT%TZ) tick=$TICKS down=$DOWN/6 temp_mc=$TEMP_MC nv=$NV_MODS xid=$XID_CNT gov_rc=$GOV_RC :: $GOV_OUT"
  printf "RUNNING ticks=%d elapsed=%ds down=%d/6 temp_mc=%s nv=%s xid=%s gov_rc=%d\n" \
    "$TICKS" "$((NOW_TS - START_TS))" "$DOWN" "$TEMP_MC" "$NV_MODS" "$XID_CNT" "$GOV_RC" > "$STATUS_FILE"

  sleep "$INTERVAL_SEC"
done
