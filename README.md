# 8-bit FIFO Design and Verification

## Overview
An 8-bit FIFO design with an 8-location memory array, input register, FSM-based read controller, and top-level integration module.

## Project files
- `fifo_design.v` — FIFO, input register, read controller, and top module.
- `fifo_tb.v` — Testbench for the `fifo_8_8` module.

## Design modules
- `fifo_8_8` — 8-bit FIFO with write, read, full, and empty signals.
- `mod_a` — Input data register.
- `mod_b` — FSM-based read controller.
- `top_fifo` — Integrates the design modules.

## Testbench
Applies reset, writes the values 5, 10, and 50, then performs three read cycles.
