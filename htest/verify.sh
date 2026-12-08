#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
O=$(realpath -m "${1:-build/verify}")
rm -rf "$O"; mkdir -p "$O"
verilator --binary --assert -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -Mdir "$O/obj" --top-module micore_tb rtl/micore_top.sv htest/micore_tb.sv
"$O/obj/Vmicore_tb" | tee "$O/verify.log"
grep -q '^PASS micore:' "$O/verify.log"
