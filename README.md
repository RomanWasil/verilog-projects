# Verilog Projects

One small Verilog design at a time, simulated with Icarus Verilog and checked in GTKWave. These are practice for the FPGA logic on my [machine health node](https://github.com/RomanWasil/machine-health-node), a 4-layer FPGA board for monitoring machine vibration. Each folder has its own README with the design, the commands to run it, and what the waveforms show.

My KiCad boards are in [pcb-design-projects](https://github.com/RomanWasil/pcb-design-projects).

| # | Project | What I practiced | Status |
|---|---------|------------------|--------|
| 1 | [Counter and LED blinker](01-counter-blinker/) | Clocked logic, synchronous reset, module hierarchy, testbenches, reading waveforms | Done, simulated |
| 2 | [4-bit ALU](02-alu-4bit/) | Combinational logic, case statements, parameters, self-checking testbench over all 2048 inputs | Done, simulated |
| 3 | [Button chain](03-button-chain/) | Synchronizer, debouncer, edge detector, shift register, testbench with a bouncing button | Done, simulated |
| 4 | [Sequence detector and traffic light](04-sequence-fsm/) | Three-block FSM style, state tables, overlapping pattern detection, timer-driven state changes | Done, simulated |
| 5 | [SPI master](05-spi-master/) | Clock divider, FSM plus shift registers, all four SPI modes, testbench with a model slave | Done, simulated |

## Larger projects

| Project | What it is | Status |
|---------|------------|--------|
| [UART with FIFO](https://github.com/RomanWasil/fpga-sensor-hub) | Transmitter, receiver and FIFO with a loopback testbench | Planned |
| [Machine health core](https://github.com/RomanWasil/fpga-vibration-filter) | Fixed-point filter, RMS and peak features, alarm, UART report | Planned |

## Tools

- Icarus Verilog 12.0 (`iverilog`, `vvp`)
- GTKWave 3.3.126
- Ubuntu on WSL
