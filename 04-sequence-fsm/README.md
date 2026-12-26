# Sequence detector and traffic light FSMs

Two small finite state machines in Verilog, both written in the three-block style (state register, next-state logic, output logic) and checked with self-checking testbenches.

1. **`1011` sequence detector.** Reads one bit per clock on `din` and raises `found` when the last four bits were 1, 0, 1, 1. Overlapping matches count, so `1011011` gives two.
2. **Traffic light.** Cycles GREEN, YELLOW, RED. A counter with a synchronous clear sets how long each colour lasts, and the three lamp outputs are one-hot.

## Files

| File | What it is |
|------|------------|
| `spec.txt` | What each circuit must do |
| `states.txt` | Next-state table for the detector, worked out before writing code |
| `seq_detect.v` | Detector, Moore FSM with 5 states |
| `tb_seq_detect.v` | Testbench: one match, an overlapping match, and a stream with no match |
| `traffic_light.v` | Traffic light FSM plus timer, with `G_TICKS`, `Y_TICKS`, `R_TICKS` parameters |
| `tb_traffic_light.v` | Testbench: checks the lamp outputs on every tick for 3 full cycles |
| `waveforms/` | Waveform images drawn from the simulation output |

## Design

### Detector

Each state means how much of `1011` has been matched. After a match the machine does not go back to the start. It goes to the state for the longest ending that still starts the pattern, which is what makes overlaps work.

| State | Meaning | din=0 | din=1 | found |
|-------|---------|-------|-------|-------|
| S0 | nothing matched | S0 | S1 | 0 |
| S1 | `1` | S2 | S1 | 0 |
| S2 | `10` | S0 | S3 | 0 |
| S3 | `101` | S2 | S4 | 0 |
| S4 | `1011` | S2 | S1 | 1 |

Five states are encoded in 3 bits (S0 = 000 to S4 = 100). The unused codes go back to S0.

### Traffic light

A counter counts clock ticks and clears when it reaches `limit - 1`, where the limit depends on the current colour. That "time up" signal is the only input that moves the state register to the next colour. Defaults are 4 ticks green, 2 yellow and 3 red, so one cycle is 9 ticks.

State codes: GREEN = 0, YELLOW = 1, RED = 2. Outputs are `green`, `yellow` and `red`, each a function of the state only (Moore).

## Run it

```
iverilog -o tb_seq.vvp tb_seq_detect.v seq_detect.v && vvp tb_seq.vvp
iverilog -o tb_tl.vvp tb_traffic_light.v traffic_light.v && vvp tb_tl.vvp
```

Each run writes a `.vcd` file that you can open with `gtkwave`.

## Results

```
PASS: matches = 3
PASS: 27 ticks, 0 errors
```

- Detector: the testbench sends `1011` (1 match), `1011011` (2 matches) and `100111010100` (0 matches) and expects 3 `found` pulses in total. They appear at 55, 125 and 155 ns.
- Traffic light: all three lamp outputs are compared with the expected pattern on each of 27 ticks, which also confirms that exactly one lamp is on at a time.

![Detector waveform](waveforms/seq-detect-waveform.png)

![Traffic light waveform](waveforms/traffic-light-waveform.png)

In the traffic light waveform the first green lasts 50 ns instead of 40 ns because it includes one clock tick while reset is still held. The testbench starts checking when reset is released.

## Design notes

- `found` is high for exactly one clock tick per match, one tick after the last bit of the pattern arrives (Moore output).
- Block 1 uses non-blocking assignments (`<=`) because it is clocked. Blocks 2 and 3 are combinational and use `=` and `assign`.
- The next-state block starts with `next_state = state;`, so every colour holds until `time_up`. This also avoids an accidental latch.

## Limits

- Simulation only. Neither design has been put on an FPGA.
- The detector testbench has no reset-in-the-middle-of-a-pattern case.
- The traffic light is only tested with the default tick counts (4, 2, 3).
- The traffic light has no input, so it cannot be tested with a stuck or noisy input.

## What I would do next

- Add a reset-in-the-middle test for the detector and a run with different tick counts for the traffic light.
- Add a pedestrian button input to the traffic light, reusing the button chain from project 3.
