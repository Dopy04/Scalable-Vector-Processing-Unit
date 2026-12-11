# Vector Adder Scalability Benchmark

## Objective

Characterize the resource usage and combinational propagation delay of the parameterized unsigned vector adder as the number of independent arithmetic lanes increases.

## Experimental setup

| Setting | Value |
| --- | --- |
| FPGA | Intel Cyclone V 5CEBA4F23C7 |
| Tool | Quartus Prime Lite 20.1.1 (Build 720) |
| Top-level entity | `adder_array` |
| DATA_WIDTH | 8 bits |
| NUM_LANES | 1, 2, 4, 8 |
| Timing corner | Slow, 1100 mV, 85 °C |
| Implementation | Combinational, automatic pin placement |

Each lane accepts two 8-bit unsigned operands and produces a 9-bit sum, preserving the carry. The lanes are independent; the total number of top-level I/O bits is `NUM_LANES * (3 * DATA_WIDTH + 1)`.

## Results

| Lanes | ALMs | I/O pins | Maximum propagation delay (ns) |
| ---: | ---: | ---: | ---: |
| 1 | 5 | 25 | 9.1 |
| 2 | 10 | 50 | 10.012 |
| 4 | 19 | 100 | 10.479 |
| 8 | 37 | 200 | 14.072 |

Raw data: [results.csv](results.csv).

### Logic utilization

![ALM utilization versus lane count](figures/alms_vs_lanes.svg)

Logic utilization scales approximately linearly: eight lanes use 7.4 times the ALMs of one lane. The dashed line represents an idealized reference of five ALMs per lane, not another experimental result.

### Propagation delay

![Propagation delay versus lane count](figures/delay_vs_lanes.svg)

The reported maximum propagation delay increases by approximately 54.6% from one to eight lanes, while arithmetic parallelism increases eightfold. Since the lanes are independent rather than cascaded, the additional delay is not an intrinsic eight-stage arithmetic dependency. Placement and routing may contribute; a detailed path comparison would be required to isolate the cause.

### External I/O limitation

The device offers 18,480 ALMs and 224 user I/O pins. The eight-lane configuration uses 37 ALMs (0.20%) and 200 pins (89.29%). The direct parallel I/O interface is therefore a much tighter resource constraint than the arithmetic logic itself. This motivates internal operand registers and a shared communication interface in subsequent milestones. Device I/O capacity does not imply that all of these pins are accessible on the development board.

## Method

1. Set the top-level entity to `adder_array` and include `rtl/adder.sv` and `rtl/adder_array.sv` in the Quartus project.
2. Keep the operand width at eight bits and compile each lane count using Analysis & Synthesis and Fitter.
3. Record ALMs and total pins from the Flow Summary.
4. Create and update the TimeQuest timing netlist; select the slow corner listed above and inspect the maximum input-to-output data path delay.

The one-, two- and eight-lane runs were generated using a local Quartus Tcl benchmark script with seed 1. The four-lane result was obtained earlier from the original Quartus project.

## Limitations

These are post-fit implementation and static timing results, not electrical measurements on the physical board. Pins were automatically assigned and no explicit timing constraints were applied. The four-lane run was compiled separately, so the results are a preliminary comparison rather than a controlled multi-seed characterization. A purely combinational circuit has no intrinsic clock frequency; the reported delays must not be interpreted as measured Fmax. No board programming is claimed.

## Conclusion

The results demonstrate approximate linear logic-area scaling and independent parallel arithmetic processing, establishing a baseline for the next SVPU milestone: a multi-operation vector ALU.
