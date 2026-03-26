#!/usr/bin/env bash
# Infrastructure health check — outputs JSON
set -euo pipefail

HOST="${1:?Usage: check.sh <ssh-host>}"

ssh "$HOST" bash <<'REMOTE'
echo "{"

# Disk
echo '"disk": ['
df -h --output=target,pcent,avail | tail -n+2 | while read mount pct avail; do
  pct_num="${pct%\%}"
  status="ok"
  [ "$pct_num" -ge 80 ] && status="warning"
  [ "$pct_num" -ge 95 ] && status="critical"
  echo "  {\"mount\": \"$mount\", \"used_pct\": $pct_num, \"available\": \"$avail\", \"status\": \"$status\"},"
done
echo '],'

# Memory
echo '"memory": {'
free -m | awk '/Mem:/ {
  total=$2; used=$3; avail=$7;
  pct=int(used/total*100);
  status="ok";
  if (avail/total < 0.1) status="warning";
  if (avail/total < 0.05) status="critical";
  printf "\"total_mb\": %d, \"used_mb\": %d, \"available_mb\": %d, \"used_pct\": %d, \"status\": \"%s\"", total, used, avail, pct, status
}'
echo '},'

# Load
echo '"load": {'
nproc_val=$(nproc)
load1=$(cat /proc/loadavg | awk '{print $1}')
status="ok"
if awk "BEGIN {exit !($load1 > $nproc_val)}" 2>/dev/null; then status="warning"; fi
echo "\"1min\": $load1, \"cores\": $nproc_val, \"status\": \"$status\""
echo '},'

# Docker
echo '"docker": ['
if command -v docker &>/dev/null; then
  docker ps -a --format '{{.Names}}\t{{.Status}}' | while IFS=$'\t' read name status; do
    s="ok"
    echo "$status" | grep -qi "up" || s="critical"
    echo "  {\"name\": \"$name\", \"status\": \"$s\", \"detail\": \"$status\"},"
  done
fi
echo ']'

echo "}"
REMOTE
