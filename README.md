
# Traffic Light Controller Using FSM

## Project Overview
This project implements a four-state Traffic Light Controller using a Finite State Machine (FSM) in Verilog.

## FSM States

| State | Encoding | Light Output |
|---|---|---|
| NS_GREEN | 000 | 1000 |
| NS_YELLOW | 001 | 0100 |
| EW_GREEN | 010 | 0010 |
| EW_YELLOW | 011 | 0001 |

## Design Features
- Four-state FSM
- 3-bit state encoding
- Positive-edge-triggered clock
- Asynchronous active-HIGH reset
- Illegal-state recovery
- X/Z-state recovery
- Default safe output for invalid states

## Project Files
- `design.v` — RTL design
- `testbench.v` — Verification testbench
- `DAY30_VERIFICATION_REPORT.md` — Final verification report


## Simulation Platform

The RTL design and testbench were developed and simulated using EDA Playground with Icarus Verilog and the Verilog-2005 standard.

### Compile

```bash
iverilog -g2005 -o out.vvp design.v testbench.v
```

### Run

```bash
vvp out.vvp
```


## Verification Results

- PASS count: 57
- FAIL count: 0
- Illegal-state tests: 4/4
- X-state tests: 4/4
- Z-state tests: 4/4

**Final Result: ALL CHECKS PASSED**

## Tools Used
- Verilog HDL
- EDA Playground — Online Verilog coding and simulation
- Icarus Verilog — Simulation engine
- Waveform Analysis: Filepeek VCD Viewer (used to visualize and analyze simulation waveforms generated in VCD format).

## Project Status
Day 30 verification completed successfully.
