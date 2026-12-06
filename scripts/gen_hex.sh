#!/usr/bin/env bash
set -euo pipefail

input_file=${1:?Usage: bash scripts/gen_hex.sh <input.asm> [output.hex]}
output_file=${2:-build/rom.hex}

mkdir -p "$(dirname -- "$output_file")"
python parser/parser.py "$input_file" "$output_file"