#!/usr/bin/env bash
set -euo pipefail

mkdir -p build

iverilog -g2012 -s top_cpu_tb -o build/in_out_sim tb/in_out_tb.sv rtl/*.sv rtl/common/*.sv
vvp build/in_out_sim "$@"