#!/usr/bin/env bash
set -euo pipefail

mkdir -p build

iverilog -g2012 -s top_cpu_tb -o build/cpu_sim \
	tests/tb/top_cpu_tb.sv rtl/cpu/*.sv rtl/cpu/common/*.sv
vvp build/cpu_sim "$@"