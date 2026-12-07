# SVA-Based Self-Checking FIFO Verification

## Project Overview

This project implements an 8-bit synchronous FIFO with 8 memory locations and adds a separate SystemVerilog Assertion (SVA) checker to verify selected FIFO behaviours during simulation.

## Project Files

- `fifo_design.v` — FIFO design and supporting modules (`fifo_8_8`, `mod_a`, `mod_b`, and `top_fifo`).
- `fifo_8_8_tb.sv` — Testbench that instantiates the FIFO DUT and the SVA checker.
- `fifo_sva.sv` — Assertion and coverage properties for the FIFO.

## Verification Checks

The SVA checker includes:

1. Checks that the write pointer remains stable when a write is requested while the FIFO is FULL.
2. Checks that the read pointer remains stable when a read is requested while the FIFO is EMPTY.
3. Checks that the output remains stable when reading is disabled.
4. Checks that the FIFO is EMPTY after reset.
5. Includes a coverage property to observe whether the FIFO reaches FULL.
6. Includes a coverage property to observe whether the FIFO reaches EMPTY.

## Tools and Technologies

- Verilog HDL
- SystemVerilog
- SystemVerilog Assertions (SVA)
- Xilinx Vivado 2025.2

## Simulation Setup

Add the three source files to the Vivado project:

- Add `fifo_design.v` under **Design Sources**.
- Add `fifo_8_8_tb.sv` and `fifo_sva.sv` under **Simulation Sources**.
- Set `fifo_8_8_tb` as the simulation top.
- Ensure the testbench and SVA files are compiled as SystemVerilog.

Run **Run Simulation → Run Behavioral Simulation**.

## Current Testbench Stimulus

The testbench applies reset, writes three data values (5, 10, and 50), and then performs three read cycles.

The current stimulus does not fill the FIFO, so the FULL coverage property is included but is not expected to be hit in this test. The EMPTY coverage property can be observed during reset and after the three reads.
