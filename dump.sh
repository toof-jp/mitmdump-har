#!/usr/bin/env bash

set -euo pipefail

mitmdump --set hardump=dump.har &
mitmdump_pid=$!

# sleep until mitmdump starts
sleep 1

readonly base_url_prefix="https://prime-numbers.toof.workers.dev/?offset="

declare -a curl_pids=()

for ((i = 0; i < 100; i++)); do
  offset=$((i * 10))
  request_url="${base_url_prefix}${offset}"

  curl --proxy http://127.0.0.1:8080 --insecure "$@" "$request_url" &
  curl_pids+=("$!")
  sleep 0.1
done

exit_code=0
for pid in "${curl_pids[@]}"; do
  if ! wait "$pid"; then
    exit_code=1
  fi
done

kill $mitmdump_pid
wait $mitmdump_pid

exit "$exit_code"
