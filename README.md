# Scalable Vector Processing Unit (SVPU)

An educational RTL project exploring a scalable vector arithmetic accelerator in SystemVerilog, from individual arithmetic units to parallel processing lanes and FPGA implementation.

## Current milestone — Parameterized arithmetic

- Unsigned parameterized adder with a carry-preserving output.
- Parallel adder array with configurable operand width and lane count.
- Modular hierarchy built with `generate` loops.
- Directed and exhaustive scalar verification; directed multi-lane verification.
- Randomized regression across 12 configurations (4,500 lane additions).
- FPGA synthesis, fitting and post-fit static timing analysis on Intel Cyclone V.

## Verification status

| Test | Status |
| --- | --- |
| 8-bit scalar adder: 65,536 distinct input pairs | Passed |
| Independent 8-bit and 16-bit instances | Passed |
| Four 8-bit lanes, directed vector test | Passed |
| Randomized regression: widths 8/16/32, lanes 1/2/4/8 | 12/12 passed |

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

## Project structure

```text
rtl/          Synthesizable SystemVerilog modules
tb/           Verification testbenches
benchmarks/   FPGA scalability data, plots and documentation
```

## Getting started

Compile `rtl/adder.sv`, then `rtl/adder_array.sv`, then the desired testbench in Questa. For example, the directed vector test is `tb/tb_adder_array.sv`. Load `work.tb_adder_array` and run the simulation. The expected final message is `ALL VECTOR TESTS PASSED`.

For randomized verification, use `tb/tb_adder_array_random.sv` and configure `DATA_WIDTH`, `NUM_LANES` and `NUM_TESTS` at elaboration.

Tools used: SystemVerilog, Questa Altera Starter FPGA Edition, Quartus Prime Lite, Git.

## Roadmap

- [x] Complete the parameterized regression and array synthesis.
- [x] Establish a resource and timing baseline for the vector adder.
- [ ] Demonstrate the design on the physical FPGA board.
- [ ] Implement a multi-operation signed arithmetic logic unit.
- [ ] Add vector lanes, registers and control logic.
- [ ] Integrate and verify the vector accelerator.
- [ ] Evaluate FPGA resource usage, timing and performance of the integrated accelerator.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
