from pathlib import Path
import subprocess

import pytest

ROOT = Path(__file__).resolve().parents[1]

CASES = [
    ("rom_ldi.hex", "05"),
    ("rom_add.hex", "0C"),
    ("rom_sub.hex", "03"),
    ("rom_load_store.hex", "05"),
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