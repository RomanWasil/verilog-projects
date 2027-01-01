# SPI master

An 8-bit SPI master in Verilog that works in all four SPI modes. It sends and receives one byte at the same time, most significant bit first.

## Files

| File | What it is |
|------|------------|
| `spec.txt` | What the circuit must do |
| `spi_master.v` | Clock divider, three-state FSM and two shift registers |
| `tb_spi_master.v` | Self-checking testbench with a model SPI slave |
| `waveforms/` | GTKWave screenshot of the simulation |

## Design

- **Clock divider.** A counter makes a `tick` every `CLKS_PER_HALF` system clocks (default 4), so one `sclk` period is 8 system clocks. No second clock is created.
- **FSM.** `IDLE` waits for `start`. `TRANSFER` toggles `sclk` for 16 edges. `FINISH` raises `cs_n` and pulses `done`.
- **Shift registers.** One drives `mosi`, one collects `miso`. `cpha` picks which edge samples.

| Mode | CPOL | CPHA | `sclk` idles | Data sampled on |
|------|------|------|--------------|-----------------|
| 0 | 0 | 0 | low | first edge |
| 1 | 0 | 1 | low | second edge |
| 2 | 1 | 0 | high | first edge |
| 3 | 1 | 1 | high | second edge |

## Run it

```
iverilog -o sim spi_master.v tb_spi_master.v
vvp sim
gtkwave spi.vcd
```

## Results

The testbench sends two bytes in each mode and checks what both sides received.

```
PASS: all 4 modes
```

![SPI transfers in all four modes](waveforms/spi-all-modes.png)

## Limits

- Simulation only. It has not been put on an FPGA or connected to a real SPI device.
- `cpol` and `cpha` must stay constant during a transfer.
- One chip select and a fixed 8-bit word.
- The testbench does not test reset during a transfer.
- `CLKS_PER_HALF` is only tested at 4.

## What I would do next

- Make the word length a parameter and add more chip selects.
- Test it on an FPGA with a real SPI sensor.
