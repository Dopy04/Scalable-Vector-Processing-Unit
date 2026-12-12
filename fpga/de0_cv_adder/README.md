# DE0-CV — Physical Adder Demonstration

## Objective

Validate the parameterized unsigned adder on a real FPGA using the on-board switches and LEDs. This demonstration uses a single 4-bit adder, not the complete vector accelerator.

## Hardware and tools

- Development board: Terasic DE0-CV
- FPGA: Intel Cyclone V 5CEBA4F23C7N (Quartus device: 5CEBA4F23C7)
- RTL synthesis and fitting: Quartus Prime Lite 20.1.1, Build 720
- USB/JTAG programming: Quartus Prime Programmer 25.1 Standard, Build 1129, with updated USB-Blaster drivers
- Configuration: volatile SRAM, via JTAG and a .sof file

## Design

The board-specific wrapper [de0_cv_adder.sv](de0_cv_adder.sv) instantiates the reusable [adder](../../rtl/adder.sv) with DATA_WIDTH = 4.

```text
 SW[3:0] (A)       SW[7:4] (B)
      |                  |
      +-----> adder <----+
                 |
             5-bit sum
                 |
             LEDR[4:0]
```

The two operands range from 0 to 15. The maximum sum is 30, so the five-bit result preserves the carry. LEDR[4] represents the carry bit and LEDR[3:0] represents the lower four result bits. The circuit is purely combinational and does not require a clock.

## Pin assignments

These assignments are stored in the tested project's [QSF file](de0_cv_adder.qsf).

| Signal | Package pin | Function |
| --- | --- | --- |
| SW[0] | U13 | A bit 0 (LSB) |
| SW[1] | V13 | A bit 1 |
| SW[2] | T13 | A bit 2 |
| SW[3] | T12 | A bit 3 |
| SW[4] | AA15 | B bit 0 (LSB) |
| SW[5] | AB15 | B bit 1 |
| SW[6] | AA14 | B bit 2 |
| SW[7] | AA13 | B bit 3 |
| LEDR[0] | AA2 | Result bit 0 (LSB) |
| LEDR[1] | AA1 | Result bit 1 |
| LEDR[2] | W2 | Result bit 2 |
| LEDR[3] | Y3 | Result bit 3 |
| LEDR[4] | N2 | Carry |

All 13 signals use 3.3-V LVTTL. The five LED outputs have an explicitly assigned 4 mA drive-strength setting and slow slew rate (0). Unused user I/O pins are configured as tri-stated inputs. The drive-strength setting is not a measurement of LED current.

## Reproducing the demonstration

1. Open [de0_cv_adder.qpf](de0_cv_adder.qpf) in Quartus Prime Lite. The project already references the reusable RTL using relative paths.
2. Check that the selected device is 5CEBA4F23C7, the top-level entity is de0_cv_adder, and the Pin Planner assignments match the table.
3. Run Processing > Start Compilation. Review Fitter warnings and verify that no pin or I/O-standard assignments have been ignored. The lack of a clock is intentional; a missing SDC may be reported for this unconstrained combinational demonstration.
4. With the board powered off, set the RUN/PROG switch to RUN. Connect the board's USB-Blaster port and the appropriate power supply, then power on the board.
5. In Quartus Prime Programmer, select USB-Blaster under Hardware Setup and use JTAG mode.
6. Use Auto Detect to identify the Cyclone V device. Associate output_files/de0_cv_adder.sof with the detected FPGA using Change File (or Add File when starting with an empty chain).
7. Enable Program/Configure and click Start. Verify successful programming before changing the switches.

The SOF file is generated locally by Quartus and is intentionally not tracked. This procedure does not write to the board's nonvolatile configuration memory.

## Experimental validation

Date: 11 December 2026. All six manual tests were reported as passing on the physical DE0-CV. Read LEDs in order LEDR[4] through LEDR[0], with 1 representing an illuminated LED.

| A (decimal) | B (decimal) | A (binary) | B (binary) | Expected sum | Expected LEDs | Result |
| ---: | ---: | --- | --- | ---: | --- | --- |
| 0 | 0 | 0000 | 0000 | 0 | 00000 | PASS |
| 1 | 1 | 0001 | 0001 | 2 | 00010 | PASS |
| 5 | 3 | 0101 | 0011 | 8 | 01000 | PASS |
| 7 | 8 | 0111 | 1000 | 15 | 01111 | PASS |
| 15 | 1 | 1111 | 0001 | 16 | 10000 | PASS |
| 15 | 15 | 1111 | 1111 | 30 | 11110 | PASS |

The last two cases validate the carry output, including the maximum representable operand pair. These are manual functional checks, not oscilloscope measurements or an exhaustive physical test of all 256 input combinations. The earlier vector-adder benchmarks are documented separately in [benchmarks/adder_array](../../benchmarks/adder_array/README.md).

## Windows USB-Blaster / JTAG troubleshooting

During the initial setup, Windows reported Device Manager Code 39 and displayed a security warning. Quartus 20.1 initially reported No Hardware. The Windows JTAG service was also registered to an older Quartus 13.1 installation.

The following sequence resolved the observed problem:

1. Install the official Quartus Prime Driver Installer 25.1 Standard. Reconnect the board and verify in Device Manager that the USB-Blaster works correctly.
2. Check the JTAG server with jtagconfig --serverinfo. The installed 25.1 server was running; the original server had pointed to Quartus 13.1.
3. Remove the stale remote server entry in Programmer > Hardware Setup > JTAG Settings. No remote JTAG service is required for a directly connected board.
4. Install and launch the stand-alone Quartus Prime Programmer and Tools 25.1. The updated Programmer detected USB-Blaster and the FPGA, and successfully loaded the SOF generated by Quartus 20.1.1.
5. If the device list contains stale or duplicate entries, clear that list and use Auto Detect again before associating the SOF with the recognized device.

Use official Altera installers. Do not disable Windows security protections to load an old driver. The successful workflow retains Quartus 20.1.1 for design and uses Programmer 25.1 for USB/JTAG programming; the exact root cause of the remaining detection issue in the older Programmer was not isolated.

## Conclusion

The parameterized scalar adder has been validated on real Cyclone V hardware, including carry generation. This closes the initial RTL-to-FPGA milestone and provides a known working board-specific integration project for subsequent SVPU developments.
