#!/bin/bash
set -euo pipefail

COLOR="${1:?Usage: gate.sh blue|green}"
CHECKS="${2:-10}"      # number of rounds, 30 seconds apart
MIN_REQUESTS=20
PROM="http://localhost:9090"

query() {
  curl -sfG "$PROM/api/v1/query" --data-urlencode "query=$1" \
    | jq -r '.data.result[0].value[1] // "nodata"'
}
less_than() { awk -v a="$1" -v b="$2" 'BEGIN { exit !(a+0 < b+0) }'; }
fail() { echo "FAIL: $1"; exit 1; }

GOOD=0
for i in $(seq 1 "$CHECKS"); do
  sleep 30

  UP=$(query "min(up{job=\"app\",color=\"$COLOR\"})")
  [[ "$UP" == "1" ]] || fail "servers not all up (up=$UP)"

  REQ=$(query "sum(increase(http_requests_total{color=\"$COLOR\"}[2m]))")
  if less_than "$REQ" "$MIN_REQUESTS"; then
    echo "round $i: waiting for traffic (requests=$REQ)"
    continue
  fi

  ERR=$(query "(sum(rate(http_requests_total{color=\"$COLOR\",status=~\"5..\"}[2m])) or vector(0)) / sum(rate(http_requests_total{color=\"$COLOR\"}[2m]))")
  less_than "$ERR" 0.02 || fail "error rate $ERR"

  P95=$(query "histogram_quantile(0.95, sum by (le) (rate(http_request_duration_seconds_bucket{color=\"$COLOR\"}[2m])))")
  less_than "$P95" 0.5 || fail "p95 latency ${P95}s"

  GOOD=$((GOOD + 1))
  echo "round $i: ok requests=$REQ errors=$ERR p95=$P95"
done

(( GOOD >= 3 )) || fail "not enough traffic to judge"
echo "PASS"
