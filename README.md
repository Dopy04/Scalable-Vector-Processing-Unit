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
- Parameterized signed SIMD ALU array with independent lanes and a shared opcode.
- Directed vector tests and automated randomized ALU regression across 12 configurations.
- Preliminary Cyclone V ALU array resource characterization for 1, 2, 4 and 8 lanes, including an output-virtual-pin experiment.

## Verification status

| Test | Status |
| --- | --- |
| 8-bit scalar adder: 65,536 distinct input pairs | Passed |
| Independent 8-bit and 16-bit instances | Passed |
| Four 8-bit adder lanes, directed vector test | Passed |
| Adder randomized regression: widths 8/16/32, lanes 1/2/4/8 | 12/12 passed |
| DE0-CV physical scalar-adder demonstration | 6/6 manual cases passed |
| 8-bit signed ALU: 262,144 exhaustive cases + 15 directed cases | 262,159/262,159 passed |
| DE0-CV physical signed 4-bit ALU demonstration | 8/8 manual cases passed |
| Signed ALU array: four 8-bit lanes, directed tests | 7/7 vectors (28 lane results) passed |
| Signed ALU array: widths 8/16/32, lanes 1/2/4/8 | 12/12 configurations (4,500 lane results) passed |

Each randomized regression (adder array and ALU array) checked 100 vectors per configuration against a 64-bit reference model: 1,200 vectors and 4,500 lane results per regression. The ALU regression includes three arithmetic operations and the reserved zero-output opcode.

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

## Parameterized SIMD ALU array

The [vector ALU](rtl/alu_array.sv) reuses the signed scalar ALU through a SystemVerilog `generate for` loop. All lanes share one 2-bit opcode and process independent signed operand pairs simultaneously. The design is currently combinational, not pipelined.

```text
             Shared 2-bit opcode
                  |
       +----------+----------+----------+
       |          |          |          |
    A0,B0      A1,B1      A2,B2      A3,B3
       v          v          v          v
    +-----+    +-----+    +-----+    +-----+
    | ALU |    | ALU |    | ALU |    | ALU |
    +-----+    +-----+    +-----+    +-----+
       |          |          |          |
      Y0         Y1         Y2         Y3
```

For `DATA_WIDTH = W` and `NUM_LANES = L`, the packed input buses A and B have W × L bits each, and Y has 2W × L bits. Lane 0 occupies the least-significant slice of each bus. The default configuration uses four 8-bit lanes and a 64-bit result bus.

### Vector verification

On 19 December 2026, the [directed testbench](tb/tb_alu_array.sv) passed seven vector tests (28 lane results) covering addition, subtraction, multiplication, the reserved opcode, signed operands and boundary values.

The [randomized testbench](tb/tb_alu_array_random.sv) generates pseudo-random operands independently for each lane, interprets them as signed two's-complement values, and calculates expected results using a separate 64-bit signed reference model. Opcodes cycle deterministically through all four values; with 100 vectors per configuration, each opcode receives 25 vectors.

The [Questa regression script](scripts/run_alu_regression.do) automatically elaborates and tests all twelve configurations:

| Operand width | 1 lane | 2 lanes | 4 lanes | 8 lanes |
| ---: | ---: | ---: | ---: | ---: |
| 8 bits | 100/100 | 100/100 | 100/100 | 100/100 |
| 16 bits | 100/100 | 100/100 | 100/100 | 100/100 |
| 32 bits | 100/100 | 100/100 | 100/100 | 100/100 |

Each cell is the number of passed vectors versus the number tested.

| Regression metric | Result |
| --- | ---: |
| Configurations passed | 12/12 |
| Vectors passed | 1,200 |
| Lane results checked | 4,500 |
| Failed configurations | 0 |

The 4,500 results include 1,125 checks for each opcode, including the reserved opcode. These are randomized functional tests, not exhaustive coverage of the vector input space.

To reproduce the regression, run the following command in the Questa Transcript from the repository root:

```tcl
do scripts/run_alu_regression.do
```

Expected final output:

```text
SVPU ALU REGRESSION RESULTS
Configurations passed: 12
Vectors passed: 1200
Lane checks passed: 4500
ALL REGRESSION TESTS PASSED
```

### Preliminary FPGA characterization

On 21 December 2026, the signed 8-bit ALU array was compiled in Quartus Prime Lite 20.1.1 for Cyclone V 5CEBA4F23C7.

| Lanes | ALMs | DSP blocks | Physical I/O pins | Virtual output pins | Maximum reported path delay (ns) | From / to | Logic levels |
| ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | 18 | 1 | 34 | 0 | 13.758 | `b[6]` → `y[8]` | 3 |
| 2 | 35 | 2 | 66 | 0 | 14.795 | `b[6]` → `y[13]` | 3 |
| 4 | 69 | 4 | 130 | 0 | 21.939 | `b[21]` → `y[36]` | 3 |
| 8 | 204 | 8 | 130 | 128 | Not obtained | — | — |

The first three configurations use ordinary top-level I/O ports. ALM use scales approximately linearly, and Quartus reports one DSP block per lane for the 8-bit configurations.

With the full buses exposed as top-level ports, the interface requires 4W × L + 2 pins. Eight 8-bit lanes require 258 pins, exceeding the device's 224 user I/O pins. To characterize that configuration, all 128 output bits were assigned as virtual pins, preserving 130 physical inputs. The compilation succeeded. The TimeQuest path report did not complete; no delay value is reported.

The eight-lane ALM count includes the effects of the different I/O mapping and associated implementation choices. It is not a like-for-like comparison with the physical-I/O configurations.

The delay values are post-fit path estimates from TimeQuest (`report_path -from [all_inputs] -to [all_outputs] -npaths 1`), not physical measurements or a clock-frequency specification. The design is combinational and has no clock constraints; automatically assigned I/O locations can affect the results. This is a preliminary characterization, not a timing-closure study.

The vector ALU has not yet been programmed and validated on the physical board. Next steps are registered data paths, control logic and a practical board interface.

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
- [x] Extend the signed ALU to parameterized parallel vector lanes.
- [x] Verify the vector ALU with directed tests and an automated 12-configuration regression.
- [x] Establish a preliminary vector ALU resource baseline and report post-fit delays for 1, 2 and 4 lanes.
- [ ] Complete comparable timing characterization of larger configurations with an appropriate registered/internal interface.
- [ ] Add registers and control logic.
- [ ] Integrate and verify the vector accelerator.
- [ ] Evaluate FPGA resource usage, timing and performance of the integrated accelerator.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
