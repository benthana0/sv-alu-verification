import subprocess
import re
from pathlib import Path

PROJECT_ROOT = Path(__file__).resolve().parent.parent


def run_command(command):
    result = subprocess.run(
        ["bash", "-c", f"source ~/vivado.sh && {command}"],
        cwd=PROJECT_ROOT,
        capture_output=True,
        text=True
    )

    if result.returncode != 0:
        raise RuntimeError(result.stdout + result.stderr)

    return result.stdout


run_command("xvlog -sv rtl/alu.sv tb/alu_tb.sv")

widths = [4, 8, 16, 32]
width_file = PROJECT_ROOT / "width.f"

print("WIDTH    PASSED    FAILED    COVERAGE")

for width in widths:

    width_file.write_text(f'-generic_top "WIDTH={width}"\n')

    run_command(f"xelab alu_tb -f width.f -s alu_sim_{width}")

    output = run_command(f"xsim alu_sim_{width} -runall")

    passed = int(re.search(r"Passed:\s*(\d+)", output).group(1))
    failed = int(re.search(r"Failed:\s*(\d+)", output).group(1))
    coverage = float(
        re.search(r"Overall Coverage:\s*([\d.]+)%", output).group(1))

    print(f"{width:<9}{passed:<10}{failed:<10}{coverage:.2f}%")

    if failed or passed != 1021 or "All ALU tests passed!" not in output:
        raise SystemExit(1)
