#!/usr/bin/env bash
set -euo pipefail

USE_VENDOR=0
RACE=0
while [[ $# -gt 0 ]]; do
  case "$1" in
    --vendor) USE_VENDOR=1; shift ;;
    --race)   RACE=1; shift ;;
    *) echo "unknown flag: $1" >&2; exit 2 ;;
  esac
done

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/.."

MODFLAG=()
[[ $USE_VENDOR -eq 1 && -d vendor ]] && MODFLAG+=("-mod=vendor")
RACEFLAG=()
[[ $RACE -eq 1 ]] && RACEFLAG+=("-race")

mkdir -p bin
if [ -d ./cmd/gcpctl ]; then
  go build "${MODFLAG[@]}" "${RACEFLAG[@]}" -o ./bin/gcpctl ./cmd/gcpctl
  echo "Built bin/gcpctl"
else
  echo "cmd/gcpctl not found." >&2
  exit 1
fi

echo "Build complete."
