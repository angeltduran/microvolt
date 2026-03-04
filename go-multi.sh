#!/usr/bin/env bash
set -eu

# Usage:
#   go-multi.sh [-p] [--] [cmd1] [cmd2] ...
# -p runs provided or default commands in parallel (logs saved); default is sequential.

PARALLEL=0
if [[ "${1:-}" == "-p" ]]; then PARALLEL=1; shift; fi

if [[ $# -gt 0 ]]; then
  COMMANDS=( "$@" )
else
  COMMANDS=(
    "gofmt -w ./"
    "go vet ./..."
    "go test ./... -v"
    "go build ./..."
  )
fi

pids=()
if [[ $PARALLEL -eq 1 ]]; then
  echo "Running ${#COMMANDS[@]} commands in parallel..."
  failures=0
  for cmd in "${COMMANDS[@]}"; do
    echo "+ $cmd"
    fname=$(printf "%s" "$cmd" | tr -c '[:alnum:]' '_' | cut -c1-80)
    bash -lc "$cmd" >"./${fname}.log" 2>&1 & pids+=($!)
  done
  for pid in "${pids[@]}"; do
    wait "$pid" || failures=$((failures+1))
  done
  if [[ $failures -gt 0 ]]; then
    echo "$failures command(s) failed" >&2
    exit 1
  fi
else
  for cmd in "${COMMANDS[@]}"; do
    echo "+ $cmd"
    if ! bash -lc "$cmd"; then
      echo "command failed: $cmd" >&2
      exit 1
    fi
  done
fi

echo "all done"
```