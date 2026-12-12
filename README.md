# Scalable Vector Processing Unit (SVPU)

An educational RTL project exploring a scalable vector arithmetic accelerator in SystemVerilog, from individual arithmetic units to parallel processing lanes and FPGA implementation.

## Completed milestone — Parameterized arithmetic and FPGA validation

- Unsigned parameterized adder with a carry-preserving output.
- Parallel adder array with configurable operand width and lane count.
- Modular hierarchy built with `generate` loops.
- Directed and exhaustive scalar verification; directed multi-lane verification.
- Randomized regression across 12 configurations (4,500 lane additions).
- FPGA synthesis, fitting and post-fit static timing analysis on Intel Cyclone V.
- Physical demonstration of the reusable 4-bit adder on the Terasic DE0-CV using switches and LEDs.

## Verification status

| Test | Status |
| --- | --- |
| 8-bit scalar adder: 65,536 distinct input pairs | Passed |
| Independent 8-bit and 16-bit instances | Passed |
| Four 8-bit lanes, directed vector test | Passed |
| Randomized regression: widths 8/16/32, lanes 1/2/4/8 | 12/12 passed |
| DE0-CV physical scalar-adder demonstration | 6/6 manual cases passed |

The randomized regression checked 100 vectors per configuration against a 64-bit reference model: 1,200 vectors and 4,500 individual lane additions in total.

## FPGA scalability

Initial post-fit results for 8-bit unsigned operands on a Cyclone V 5CEBA4F23C7:

| Lanes | ALMs | I/O pins | Propagation delay (ns) |
| ---: | ---: | ---: | ---: |
| 1 | 5 | 25 | 9.1 |
| 2 | 10 | 50 | 10.012 |
| 4 | 19 | 100 | 10.479 |
| 8 | 37 | 200 | 14.072 |

[Full benchmark, methodology, plots and limitations](benchmarks/adder_array/README.md).

The results show approximately linear logic utilization and a substantial external I/O constraint. Timing values are post-fit estimates, not physical measurements or clock frequency specifications.

## Physical FPGA demonstration

On 11 December 2026, the reusable scalar adder was programmed onto a Terasic DE0-CV (Cyclone V) and tested using eight on-board switches and five LEDs. All six manual cases passed, including 15 + 1 = 16 and 15 + 15 = 30, which exercise the carry bit.

The design was compiled in Quartus Prime Lite 20.1.1 and programmed through USB-Blaster using Quartus Prime Programmer 25.1 after resolving Windows driver and JTAG detection issues.

[Board project, pin mapping, test results and programming guide](fpga/de0_cv_adder/README.md).

This is a physical demonstration of a single 4-bit arithmetic unit; the full vector array has been verified in simulation and characterized with post-fit reports, but has not yet been demonstrated on the board.

## Project structure

```text
rtl/          Synthesizable SystemVerilog modules
tb/           Verification testbenches
scripts/      Questa regression and Quartus benchmark scripts
fpga/         Quartus projects, including the DE0-CV demonstration
benchmarks/   FPGA scalability data, plots and documentation
```

## Getting started

Compile `rtl/adder.sv`, then `rtl/adder_array.sv`, then the desired testbench in Questa. For example, the directed vector test is `tb/tb_adder_array.sv`. Load `work.tb_adder_array` and run the simulation. The expected final message is `ALL VECTOR TESTS PASSED`.

For randomized verification, use `tb/tb_adder_array_random.sv` and configure `DATA_WIDTH`, `NUM_LANES` and `NUM_TESTS` at elaboration.

To reproduce the 12-configuration simulation regression, execute the following command in the Questa Transcript from the repository root:

```tcl
do scripts/run_adder_regression.do
```

For the post-fit benchmark, set `width` and `lanes` in [run_adder_benchmark.tcl](scripts/run_adder_benchmark.tcl), then invoke `quartus_sh -t scripts/run_adder_benchmark.tcl` from the repository root with Quartus available on the command path. The script runs synthesis and fitting for one configuration; resource and timing results are collected from Quartus and TimeQuest. Keep generated files under the ignored benchmark runs directory.

Tools used: SystemVerilog, Questa Altera Starter FPGA Edition, Quartus Prime Lite, Quartus Prime Programmer, Git.

## Roadmap

- [x] Complete the parameterized regression and array synthesis.
- [x] Establish a resource and timing baseline for the vector adder.
- [x] Demonstrate the scalar adder on the physical FPGA board.
- [ ] Implement a multi-operation signed arithmetic logic unit.
- [ ] Add vector lanes, registers and control logic.
- [ ] Integrate and verify the vector accelerator.
- [ ] Evaluate FPGA resource usage, timing and performance of the integrated accelerator.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
