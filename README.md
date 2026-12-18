# Scalable Vector Processing Unit (SVPU)

An educational RTL project exploring a scalable vector arithmetic accelerator in SystemVerilog, from individual arithmetic units to parallel processing lanes and FPGA implementation.

## Completed milestones — Parameterized arithmetic and FPGA validation

- Unsigned parameterized adder with a carry-preserving output.
- Parallel adder array with configurable operand width and lane count.
- Modular hierarchy built with `generate` loops.
- Directed and exhaustive scalar verification; directed multi-lane verification.
- Randomized regression across 12 configurations (4,500 lane additions).
- FPGA synthesis, fitting and post-fit static timing analysis on Intel Cyclone V.
- Physical demonstration of the reusable 4-bit adder on the Terasic DE0-CV using switches and LEDs.
- Signed, parameterized scalar ALU supporting addition, subtraction and multiplication.
- Exhaustive 8-bit ALU verification and signed 4-bit ALU demonstration on the DE0-CV.

## Verification status

| Test | Status |
| --- | --- |
| 8-bit scalar adder: 65,536 distinct input pairs | Passed |
| Independent 8-bit and 16-bit instances | Passed |
| Four 8-bit lanes, directed vector test | Passed |
| Randomized regression: widths 8/16/32, lanes 1/2/4/8 | 12/12 passed |
| DE0-CV physical scalar-adder demonstration | 6/6 manual cases passed |
| 8-bit signed ALU: 262,144 exhaustive cases + 15 directed cases | 262,159/262,159 passed |
| DE0-CV physical signed 4-bit ALU demonstration | 8/8 manual cases passed |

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

## Signed scalar ALU

The [parameterized ALU](rtl/alu.sv) implements combinational signed two's-complement arithmetic with `DATA_WIDTH`-bit operands and a `2*DATA_WIDTH`-bit result. The output width preserves the full product as well as signed sums and differences for the tested configurations.

| Opcode | Operation |
| --- | --- |
| `00` | Addition |
| `01` | Subtraction |
| `10` | Multiplication |
| `11` | Reserved (zero output) |

### RTL verification

The [self-checking testbench](tb/tb_alu.sv) exercises all 256 × 256 signed input pairs for each of the four binary opcodes at an operand width of 8 bits.

- Exhaustive cases: 262,144.
- Additional directed cases: 15.
- Total passed: **262,159**, with no failures.
- Simulated time: 2,621,590 ns (10 ns per test).

To reproduce the test in Questa, compile `rtl/alu.sv` and `tb/tb_alu.sv`, load `work.tb_alu` and run all. The expected message is `Tests passed: 262159`, followed by the intentional `$stop`.

### FPGA implementation results

Quartus Prime Lite 20.1.1 compilation of the standalone [8-bit ALU project](fpga/alu/) for the Cyclone V 5CEBA4F23C7:

| Metric | Result |
| --- | ---: |
| Input operand width | 8 bits |
| Output width | 16 bits |
| ALMs | 18 |
| Registers | 0 |
| DSP blocks | 1 |
| I/O pins | 34 |
| Compilation errors | 0 |

These are compilation resource counts, not measured performance. The ALU is combinational; no clock frequency is claimed.

### Physical validation on the DE0-CV

On 18 December 2026, the [DE0-CV ALU project](fpga/de0_cv_alu/) was programmed and manually tested using a 4-bit signed configuration of the same RTL. All eight directed hardware checks passed.

| Board signal | Function |
| --- | --- |
| `SW[3:0]` | Signed operand A |
| `SW[7:4]` | Signed operand B |
| `SW[9:8]` | Opcode |
| `LEDR[7:0]` | Signed result in two's complement |

| Operation | A | B | Expected result | LED pattern | Status |
| --- | ---: | ---: | ---: | --- | --- |
| ADD | 3 | 4 | 7 | `00000111` | Pass |
| ADD | -8 | -8 | -16 | `11110000` | Pass |
| SUB | 2 | 7 | -5 | `11111011` | Pass |
| SUB | 7 | -8 | 15 | `00001111` | Pass |
| MUL | 3 | 4 | 12 | `00001100` | Pass |
| MUL | -3 | 4 | -12 | `11110100` | Pass |
| MUL | -8 | -8 | 64 | `01000000` | Pass |
| Reserved | 3 | 4 | 0 | `00000000` | Pass |

The exhaustive RTL verification and resource characterization use 8-bit operands, while the physical demonstration uses 4-bit operands to fit the board switches. The physical checks are directed functional tests, not exhaustive hardware or timing measurements.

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
- [x] Implement and exhaustively verify a multi-operation signed arithmetic logic unit.
- [x] Synthesize the scalar ALU and demonstrate it on the physical FPGA board.
- [ ] Extend the signed ALU to parameterized parallel vector lanes.
- [ ] Add registers and control logic.
- [ ] Integrate and verify the vector accelerator.
- [ ] Evaluate FPGA resource usage, timing and performance of the integrated accelerator.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
