#!/usr/bin/env bash
set -euo pipefail

MIN_MAJOR=1
MIN_MINOR=21
DEFAULT_MODULE="github.com/Atledbet11/pico2-gc-controller-api"
MODULE="${MODULE:-}"  # override with env if you want

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$here/.."

if ! command -v go >/dev/null 2>&1; then
  echo "Go toolchain not found. Install Go ${MIN_MAJOR}.${MIN_MINOR}+ and retry." >&2
  exit 1
fi

VER="$(go version)"
MAJOR="$(echo "$VER" | sed -E 's/.*go([0-9]+)\.([0-9]+).*/\1/')"
MINOR="$(echo "$VER" | sed -E 's/.*go([0-9]+)\.([0-9]+).*/\2/')"
if [ "$MAJOR" -lt "$MIN_MAJOR" ] || { [ "$MAJOR" -eq "$MIN_MAJOR" ] && [ "$MINOR" -lt "$MIN_MINOR" ]; }; then
  echo "Go ${MIN_MAJOR}.${MIN_MINOR}+ required (found: $VER)" >&2
  exit 1
fi

if [ ! -f go.mod ]; then
  MODULE="${MODULE:-$DEFAULT_MODULE}"
  echo "Initializing module: $MODULE"
  go mod init "$MODULE"
else
  echo "Using module: $(go list -m)"
fi

echo "Tidying module..."
go mod tidy

echo "Downloading deps to cache..."
go mod download

mkdir -p bin
if [ -d ./cmd/gcpctl ]; then
  go build -o ./bin/gcpctl ./cmd/gcpctl
  echo "Bootstrap complete. Binary at bin/gcpctl"
else
  echo "cmd/gcpctl not found." >&2
  exit 1
fi
