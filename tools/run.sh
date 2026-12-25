#!/bin/sh
# Run the Rutz Game shop server from the project root (so public/ and data/ resolve).
set -e
cd "$(dirname "$0")/.."
BIN="${1:-/tmp/out/shop}"
mkdir -p data
exec "$BIN"
