from pathlib import Path
import subprocess

import pytest

ROOT = Path(__file__).resolve().parents[1]

CASES = [
    ("rom_ldi.hex", "05"),
    ("rom_add.hex", "0C"),
    ("rom_sub.hex", "03"),
    ("rom_load_store.hex", "05"),
    ("rom_jump.hex", "00"),
    ("rom_bez.hex", "42"),
    ("rom_benz.hex", "42"),
    ("rom_bec.hex", "42"),
    ("rom_benc.hex", "42"),
    ("rom_bev.hex", "42"),
    ("rom_bev_not_taken.hex", "EE"),
    ("rom_benv.hex", "42"),
    ("rom_benv_not_taken.hex", "EE"),
    ("rom_ben.hex", "42"),
    ("rom_ben_not_taken.hex", "EE"),
    ("rom_benn.hex", "42"),
    ("rom_benn_not_taken.hex", "EE"),
]


@pytest.mark.parametrize(("hex_file", "expected_acc"), CASES)
def test_cpu_program(hex_file, expected_acc):
    result = subprocess.run(
        [
            "bash",
            "./run_tb.sh",
            f"+ROM=tests/hex/{hex_file}",
            f"+EXPECT_ACC={expected_acc}",
        ],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )

    assert result.returncode == 0, result.stdout + result.stderr


def test_in_out():
    result = subprocess.run(
        ["bash", "./run_io_tb.sh"],
        cwd=ROOT,
        capture_output=True,
        text=True,
    )
    assert result.returncode == 0, result.stdout + result.stderr
