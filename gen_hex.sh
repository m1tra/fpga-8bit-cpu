input_file=$1
output_file=${2:-tests/hex/rom.hex}

mkdir -p "$(dirname "$output_file")"
python parser/parser.py "$input_file" "$output_file"