#!/bin/sh
# Build the Rutz Game shop crate with the Rattle compiler.
# Override RATTLE_BIN / RATTLE_LIB / OUT_DIR if the toolchain lives elsewhere.
set -e
cd "$(dirname "$0")/.."

RATTLE_BIN="${RATTLE_BIN:-/opt/rt/rattle/bin/rattle}"
RATTLE_LIB="${RATTLE_LIB:-/opt/rt/rattle/lib}"
OUT_DIR="${OUT_DIR:-/tmp/out}"
mkdir -p "$OUT_DIR"

"$RATTLE_BIN" build --unproved --threads 6 --crate-name shop --output "$OUT_DIR/shop" \
  --library-crates core,os,access,heap,global,alloc,std \
  core="$RATTLE_LIB/core.rti" \
  os="$RATTLE_LIB/os.rti" \
  access="$RATTLE_LIB/access.rti" \
  heap="$RATTLE_LIB/heap.rti" \
  global="$RATTLE_LIB/global.rti" \
  alloc="$RATTLE_LIB/alloc.rti" \
  std="$RATTLE_LIB/std.rti" \
  shop=src/main.rt,core,std

echo "Built $OUT_DIR/shop"
