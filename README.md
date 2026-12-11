# Scalable Vector Processing Unit (SVPU)

An educational RTL project exploring a scalable vector arithmetic accelerator in SystemVerilog, from individual arithmetic units to parallel processing lanes and FPGA implementation.

## Current milestone — Parameterized arithmetic

- Unsigned parameterized adder with a carry-preserving output.
- Parallel adder array with configurable operand width and lane count.
- Modular hierarchy built with `generate` loops.
- Directed and exhaustive scalar verification; directed multi-lane verification.
- Parameterized randomized testbench with a 64-bit reference model (regression pending).
- Initial scalar synthesis in Quartus Prime; array synthesis and timing analysis pending.

## Verification status

| Test | Status |
| --- | --- |
| 8-bit scalar adder: 65,536 distinct input pairs | Passed |
| Independent 8-bit and 16-bit instances | Passed |
| Four 8-bit lanes, directed vector test | Passed |
| Randomized regression: widths 8/16/32, lanes 1/2/4/8 | Pending |

## Project structure

```text
rtl/          Synthesizable SystemVerilog modules
tb/           Verification testbenches
scripts/      Simulation automation (planned)
fpga/         FPGA synthesis projects
benchmarks/   Performance evaluation (planned)
docs/         Design documentation
```

## Getting started

Compile `rtl/adder.sv`, then `rtl/adder_array.sv`, then the desired testbench in Questa. For example, the directed vector test is `tb/tb_adder_array.sv`. Load `work.tb_adder_array` and run the simulation. The expected final message is `ALL VECTOR TESTS PASSED`.

Tools used: SystemVerilog, Questa Altera Starter FPGA Edition, Quartus Prime Lite, Git.

## Roadmap

- [ ] Complete the parameterized regression and array synthesis.
- [ ] Implement a multi-operation signed arithmetic logic unit.
- [ ] Add vector lanes, registers and control logic.
- [ ] Integrate and verify the vector accelerator.
- [ ] Evaluate FPGA resource usage, timing and performance.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
