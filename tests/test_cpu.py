from pathlib import Path
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]

CASES = [
    ("ldi.asm", "05"),
    ("add.asm", "0C"),
    ("sub.asm", "03"),
    ("load_store.asm", "05"),
    ("jump.asm", "00"),
    ("bez.asm", "42"),
    ("benz.asm", "42"),
    ("bec.asm", "42"),
    ("benc.asm", "42"),
    ("bev.asm", "42"),
    ("bev_not_taken.asm", "EE"),
    ("benv.asm", "42"),
    ("benv_not_taken.asm", "EE"),
    ("ben.asm", "42"),
    ("ben_not_taken.asm", "EE"),
    ("benn.asm", "42"),
    ("benn_not_taken.asm", "EE"),
]


def assemble_program(asm_file, hex_file):
    result = subprocess.run(
        [
            sys.executable,
            str(ROOT / "parser" / "parser.py"),
            str(ROOT / "tests" / "asm" / asm_file),
            str(hex_file),
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stdout + result.stderr


@pytest.mark.parametrize(("asm_file", "expected_acc"), CASES)
def test_cpu_program(asm_file, expected_acc, tmp_path):
    hex_file = tmp_path / "program.hex"
    assemble_program(asm_file, hex_file)

    result = subprocess.run(
        [
            "bash",
            "./scripts/run_tb.sh",
            f"+ROM={hex_file}",
            f"+EXPECT_ACC={expected_acc}",
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )

    assert result.returncode == 0, result.stdout + result.stderr


def test_in_out(tmp_path):
    hex_file = tmp_path / "in_out.hex"
    assemble_program("in_out.asm", hex_file)

    result = subprocess.run(
        ["bash", "./scripts/run_io_tb.sh", f"+ROM={hex_file}"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stdout + result.stderr
