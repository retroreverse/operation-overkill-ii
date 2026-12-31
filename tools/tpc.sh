#!/bin/sh
# usage: tpc.sh DIR MAIN [opts]   compile DIR/MAIN with the pinned TPC 7.0 under emu2
R=/home/retroreverse/agent/dedos; d=$1; m=$2; shift 2
cp -n $R/toolchains/${TPVER:-tp700}/TPC.EXE $R/toolchains/${TPVER:-tp700}/TURBO.TPL "$d"/ 2>/dev/null
cd "$d" && timeout ${TPTIME:-120} $R/tools/emu2/emu2 TPC.EXE /B /GD /L "$@" $m 2>&1 | tr '\r' '\n' | grep -E 'Error|error|bytes code|Warn|^ *\^|^[^(]*$' 
