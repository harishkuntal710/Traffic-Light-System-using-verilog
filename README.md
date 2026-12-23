# Traffic Light Controller Using Verilog HDL

A parameterized traffic-light controller implemented in **Verilog HDL** using a
**one-hot finite state machine (FSM)**. The controller cycles through RED,
YELLOW, and GREEN, and supports an active-low asynchronous reset and an enable
input.

This repository is an improved, reproducible version of my first Verilog
traffic-light project. It separates synthesizable RTL from the testbench and
includes automated simulation instructions.

## Features

- Four FSM states: `OFF`, `RED`, `YELLOW`, and `GREEN`
- One-hot state encoding
- Parameterized timer terminal counts
- Active-low asynchronous reset (`rst_n`)
- `enable = 0` forces the controller to `OFF` and clears the timer
- Moore-style traffic-light outputs
- Self-checking Verilog testbench
- Icarus Verilog simulation and GTKWave waveform support
- GitHub Actions workflow to run the simulation on pushes and pull requests

## Block-level view

```text
             +---------------------------+
 clk ------->|                           |----> red
 rst_n ----->|  Timer-based FSM           |----> yellow
 enable ---->|  Traffic Light Controller |----> green
             |                           |
             +---------------------------+
                         |
                         +---------------- state_out (debug)
```

## FSM sequence

| Current state | Condition | Next state |
|---|---|---|
| OFF | `enable = 1` | RED |
| RED | timer reaches `RED_TICKS` | YELLOW |
| YELLOW | timer reaches `YELLOW_TICKS` | GREEN |
| GREEN | timer reaches `GREEN_TICKS` | RED |
| Any state | `enable = 0` | OFF |

State encoding:

| State | One-hot encoding |
|---|---|
| OFF | `0001` |
| RED | `0010` |
| YELLOW | `0100` |
| GREEN | `1000` |

The default terminal-count parameters preserve the original project's
thresholds: RED = 50, YELLOW = 10, GREEN = 30. Because the counter starts at
zero and the transition is made when the count is equal to the threshold, the
number of active clock intervals in a phase is the threshold plus one.
These values are **clock counts, not seconds**. To calculate real-time
durations, choose values using the clock frequency and desired phase duration.

## Repository structure

```text
.
├── .github/
│   └── workflows/
│       └── iverilog.yml
├── docs/
│   └── fsm_state_diagram.mmd
├── rtl/
│   └── traffic_light_controller.v
├── tb/
│   └── tb_traffic_light_controller.v
├── .gitignore
├── Makefile
└── README.md
```

## Requirements

- Icarus Verilog (`iverilog` and `vvp`)
- GNU Make (optional; commands are also provided below)
- GTKWave (optional, for viewing waveforms)

## Run the simulation

From the repository root:

```bash
make test
```

Or run the commands manually:

```bash
mkdir -p build
iverilog -g2012 -Wall -o build/traffic_light_sim \
  rtl/traffic_light_controller.v \
  tb/tb_traffic_light_controller.v
vvp build/traffic_light_sim
```

A successful run prints:

```text
PASS: all traffic-light controller checks completed.
```

The testbench writes `build/traffic_light.vcd`. Open it with:

```bash
gtkwave build/traffic_light.vcd
```

## Verification performed by the testbench

The self-checking testbench checks:

1. Asynchronous reset selects `OFF`.
2. Enabling the controller starts the sequence at `RED`.
3. The normal sequence progresses `RED -> YELLOW -> GREEN -> RED`.
4. Disabling the controller selects `OFF`.
5. Re-enabling restarts at `RED`.
6. Asserting reset while running immediately selects `OFF`.
7. A timeout catches a stalled simulation.

The testbench uses short parameter values to keep simulation time low. The RTL
defaults remain set to the original project's timer thresholds.

## Design notes

- The RTL uses nonblocking assignments for clocked state and counter updates.
- The output logic is combinational and fully assigns all outputs, avoiding
  inferred latches.
- `state_out` is exposed for simulation/debug visibility; it is not required
  for normal external use.
- This is a single-road educational controller, not a complete road
  intersection controller. It does not include pedestrian requests, vehicle
  sensors, emergency-vehicle priority, or safety-certified timing.

## Future improvements

- Add a second road and enforce mutually exclusive green signals.
- Add pedestrian crossing request and walk timing.
- Add constrained-random or SystemVerilog assertions-based verification.
- Synthesize for an FPGA and document resource utilization.
- Add a board-level pin constraint file and hardware demonstration.

## Tools

- Verilog HDL
- Icarus Verilog
- GTKWave
- GitHub Actions

## Author

**Harish Kuntal**

Electronics and Communication Engineering

MIT World Peace University, Pune
