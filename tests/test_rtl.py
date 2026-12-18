from pathlib import Path
import subprocess
import sys

import pytest

ROOT = Path(__file__).resolve().parents[1]
CPU = ROOT / "rtl" / "cpu"
DRIVERS = ROOT / "rtl" / "drivers"


@pytest.mark.parametrize(
    "bench,sources",
    [
        ("alu_tb", [CPU / "alu.sv", CPU / "common" / "adder.sv"]),
        ("seven_segment_tb", [DRIVERS / "seven_segment.sv"]),
        ("tm1638_tb", [DRIVERS / "tm1638.sv"]),
        (
            "top_tm1638_tb",
            [ROOT / "board" / "top.sv", *CPU.rglob("*.sv"), *DRIVERS.glob("*.sv")],
        ),
    ],
    ids=["alu", "seven_segment", "tm1638", "board"],
)
def test_rtl(bench, sources, tmp_path):
    if bench == "top_tm1638_tb":
        rom = tmp_path / "build" / "counter.hex"
        rom.parent.mkdir()
        subprocess.run(
            [sys.executable, ROOT / "parser/parser.py", ROOT / "examples/display.asm", rom],
            check=True,
        )

    simulation = tmp_path / bench
    subprocess.run(
        [
            "iverilog", "-g2012", "-s", bench, "-o", simulation,
            ROOT / "tests/tb" / f"{bench}.sv", *sources,
        ],
        check=True,
    )
    subprocess.run(["vvp", simulation], cwd=tmp_path, check=True, timeout=120)
