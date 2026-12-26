# Scalable Vector Processing Unit (SVPU)

An educational RTL project exploring a scalable vector arithmetic accelerator in SystemVerilog, from individual arithmetic units to parallel processing lanes and FPGA implementation.

## Completed milestones — Arithmetic, FPGA validation and registered datapath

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
- Registered vector ALU with synchronous reset, valid propagation and one-cycle capture-to-output latency.
- Directed and randomized pipeline verification (112 checks), plus constrained post-fit timing analysis at 50 MHz across four timing models.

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
| Registered ALU array: four 8-bit lanes | 112/112 checks passed (including 320 randomized lane results) |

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

The [vector ALU](rtl/alu_array.sv) reuses the signed scalar ALU through a SystemVerilog `generate for` loop. All lanes share one 2-bit opcode and process independent signed operand pairs simultaneously. This module is combinational and is reused unchanged inside the registered wrapper described below.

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

The vector ALU has not yet been programmed and validated on the physical board. The registered datapath is described next; system control and a practical board interface remain pending.

## Registered vector datapath

On 26 December 2026, the [registered ALU array](rtl/alu_array_pipeline.sv) was implemented, simulated and compiled for Cyclone V. It reuses the combinational ALU array between input and output registers, with a synchronous active-high reset and aligned data-valid signals.

```text
a, b, opcode --> Input registers --> ALU array --> Output register --> y
in_valid -----> valid_reg -----------------------> out_valid
                 ^                                  ^
                 +--------------- clk --------------+
```

- A valid vector accepted at rising edge N produces its registered result at edge N+1.
- With continuous valid inputs, the initiation interval is one clock cycle (four lane results per cycle in the default configuration).
- Invalid cycles propagate as bubbles; the data registers retain their previous contents when disabled. Reset cancels pending operations and clears the registers.
- This is a registered combinational datapath, not an internally split arithmetic pipeline. There is no ready/backpressure interface yet.

### Functional verification

The [self-checking pipeline testbench](tb/tb_alu_array_pipeline.sv) uses a one-entry reference scoreboard, drives inputs on falling edges and checks outputs after rising edges. It verifies reset, latency, consecutive different opcodes, bubbles, cancellation by reset and recovery through randomized stimulus.

| Metric | Result |
| --- | ---: |
| Configuration | 4 × signed 8-bit lanes |
| Directed checks | 10/10 |
| Random stimulus cycles | 100 |
| Valid randomized vectors | 80 |
| Invalid randomized cycles | 20 |
| Randomized lane results checked | 320 |
| Final drain checks | 2/2 |
| Total checks passed | **112/112** |
| Simulated time | 1,136 ns |

The randomized operands are pseudo-random, while opcodes and bubbles follow deterministic patterns. The 320 lane results include checks of the reserved opcode. These checks cover one pipeline configuration, not an exhaustive or parameter-sweep verification of the pipeline.

To reproduce in Questa from the repository root:

```tcl
vlog -sv rtl/alu.sv rtl/alu_array.sv rtl/alu_array_pipeline.sv tb/tb_alu_array_pipeline.sv
vsim work.tb_alu_array_pipeline
run -all
```

Expected final output:

```text
Reset test passed
Pipeline addition test passed
Consecutive operations and bubble tests passed
Reset during processing passed
Random pipeline tests passed
Tests passed: 112
```

The testbench intentionally stops with `$stop`.

### FPGA implementation and timing constraints

[Quartus project](fpga/alu_array_pipeline/alu_array_pipeline.qpf) | [SDC constraints](fpga/alu_array_pipeline/alu_array_pipeline.sdc)

Quartus Prime Lite 20.1.1, Cyclone V 5CEBA4F23C7, four 8-bit lanes. The SDC defines a 20 ns (50 MHz) target clock and derives clock uncertainty.

| Metric | Combinational array | Registered array |
| --- | ---: | ---: |
| ALMs | 69 | 108 |
| Registers | 0 | 132 |
| DSP blocks | 4 | 4 |
| Top-level I/O pins | 130 | 134 |

The 132 registers match the logical count: 67 input/control bits and 65 output/control bits. The four additional pins are clock, reset, input valid and output valid. ALM use increases by 39 (+56.5%), while the DSP count is unchanged.

#### Post-fit multicorner timing at 50 MHz

| Operating model (1100 mV) | Setup slack (ns) | Hold slack (ns) |
| --- | ---: | ---: |
| Slow, 85 °C | +12.339 | +0.557 |
| Slow, 0 °C | **+12.160** | +0.527 |
| Fast, 85 °C | +16.320 | +0.270 |
| Fast, 0 °C | +16.473 | **+0.241** |

The reported Fmax at Slow 85 °C is 130.53 MHz; setup and hold endpoint TNS are both zero at that corner. All four reported setup and hold slacks are positive. Separate TNS values were not recorded for the other three models.

The worst reported setup slack corresponds to an effective minimum period of approximately 7.840 ns (20 ns − 12.160 ns), or **127.55 MHz** as a derived estimate, not a separately reported Restricted Fmax.

#### Critical setup path — Slow 0 °C

| Metric | Value |
| --- | --- |
| Source | `alu_array:u_alu_array\|alu:gen_alu[3].alu_inst\|Mult0~264` |
| Destination | `y[53]~reg0` (lane 3, result bit 5) |
| Data delay | 7.161 ns |
| Cell delay | 5.582 ns (78%) |
| Interconnect delay | 1.579 ns (22%) |
| Clock skew | −0.579 ns |
| Reported logic levels | 1 |
| Setup slack | +12.160 ns |

The reported source is multiplier-associated logic in lane 3; its exact physical register/DSP mapping requires inspection of the detailed data path. The logic-level count does not describe the internal gate count of the multiplier.

At the target 50 MHz, the ideal arithmetic throughput is 200 million lane operations/s (50 million vectors/s with continuous valid inputs), with 20 ns capture-to-output latency. This is a core-level calculation, not measured system throughput.

**Scope and limitations:** These results are post-fit static timing estimates from the development session, not physical measurements. External pin assignments and input/output delay constraints for a real board interface are not yet established. The combinational array's earlier pin-to-pin delays are not directly comparable with the registered core's clock-to-clock paths. The registered array has not yet been programmed and verified on the DE0-CV. Controller, buffering/flow control, communication and end-to-end hardware validation remain future work.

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
- [x] Add input/output registers, synchronous reset and valid propagation.
- [x] Verify pipeline latency, consecutive operations, bubbles and reset with a scoreboard.
- [x] Establish a 50 MHz constrained post-fit resource and internal timing baseline for four 8-bit lanes.
- [ ] Design the controller FSM and transaction/flow-control interface.
- [ ] Define a host-to-FPGA transport and board-level pin/timing constraints.
- [ ] Integrate and verify the vector accelerator.
- [ ] Demonstrate the integrated accelerator on the physical DE0-CV with host-generated test vectors.
- [ ] Evaluate FPGA resource usage, timing and end-to-end performance of the integrated accelerator.
- [ ] Explore quantized machine-learning operations as a future extension.

This is a work in progress, not a finished RISC-V vector processor or a fabricated ASIC.
