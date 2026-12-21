# sv-alu-verification

I set out to gain hands-on experience with SystemVerilog, digital design verification, and test automation. I built an [8-bit adder](rtl/adder.sv) and a [parameterized ALU](rtl/alu.sv) to learn how to design and verify digital hardware in SV. The ALU supports eight operations and reports zero, negative, carry, and overflow flags.

## concepts

- Writing combinational RTL and a [self-checking testbench](tb/alu_tb.sv) in SystemVerilog.
- Using XSim waveforms and functional coverage to check directed and randomized tests.
- Automating simulations with Bash and Python and running Vivado synthesis with Tcl.

## ALU results

- **4,084 checks passed** across 4-, 8-, 16-, and 32-bit configurations.
- All four configurations reached **100% of the defined functional coverage bins**.
- Vivado synthesized the 8-bit ALU for an Artix-7 using 38 LUTs and no registers or latches.

## simulation waveforms

**8-bit adder**

![XSim waveform showing the adder inputs, carry-in, sum, and carry-out](docs/adder_waveform.png)

**8-bit ALU**

![XSim waveform showing all eight ALU operations and the four status flags](docs/alu_waveform.png)

## run the tests

From the repository root in WSL, use Python 3 to test all four widths.

```bash
python3 scripts/regression.py
```

<details>
<summary>One-time setup for Vivado on Windows</summary>

Keep the repository under `/mnt/c`. Save the following as `~/vivado.sh` in WSL and adjust the path for your installation.

```bash
VIVADO_BIN='C:\AMDDesignTools\2026.2\Vivado\bin'

xvlog() {
    cmd.exe /d /c "$VIVADO_BIN\\xvlog.bat" "$@"
}

xelab() {
    cmd.exe /d /c "$VIVADO_BIN\\xelab.bat" "$@"
}

xsim() {
    cmd.exe /d /c "$VIVADO_BIN\\xsim.bat" "$@"
}
```

</details>
