#!/usr/bin/env bash
# 사용법: ./deploy/measure.sh [측정 시간(초), 기본 20]
URL="${URL:-http://localhost:8080/health}"
DURATION="${1:-20}"
INTERVAL=0.1

total=0; fail=0; last=""
end=$((SECONDS + DURATION))

echo "measuring $URL every ${INTERVAL}s for ${DURATION}s ..."
while [ $SECONDS -lt $end ]; do
  body=$(curl -s --max-time 1 -w " %{http_code}" "$URL")
  code="${body##* }"
  total=$((total + 1))
  if [ "$code" != "200" ]; then
    fail=$((fail + 1))
    echo "$(date +%T.%3N) FAIL (code=$code)"
  else
    ver=$(echo "$body" | grep -o '"version":"[^"]*"')
    if [ "$ver" != "$last" ]; then
      echo "$(date +%T.%3N) now serving $ver"
      last="$ver"
    fi
  fi
  sleep $INTERVAL
done
echo "RESULT: total=$total fail=$fail"
