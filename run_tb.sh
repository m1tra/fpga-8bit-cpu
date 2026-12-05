#!/usr/bin/env bash
set -euo pipefail

mkdir -p build

iverilog -g2012 -s top_cpu_tb -o build/cpu_sim tb/top_cpu_tb.sv rtl/*.sv rtl/common/*.sv
vvp build/cpu_sim "$@"