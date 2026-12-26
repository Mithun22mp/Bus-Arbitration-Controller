# Bus Arbitration Controller

A Verilog project implementing two bus arbitration techniques for four devices.

## Designs

1. Fixed-Priority Arbitration
   - D0 has the highest priority.
   - D3 has the lowest priority.

2. Round-Robin Arbitration
   - Rotates priority after the current owner releases the bus.
   - Provides fair access when owners eventually release the bus.

## Interface

| Signal | Width | Description |
|---|---|---|
| clk | 1 | Clock |
| rst | 1 | Active-high asynchronous reset |
| req | 4 | Request inputs |
| grant | 4 | Grant outputs |
| busy | 1 | Busy status |

## Verification

Run all testbenches:

    ./run_tests.sh

- Fixed priority: 32 checks
- Round-robin fairness: 28 checks
- Round-robin exhaustive: 60 scenarios, 361 checks
- Round-robin dynamic: 18 checks

## Requirements

- Ubuntu / WSL
- Icarus Verilog
- VVP

## Author

Mithun

## GitHub

https://github.com/Mithun22mp/Bus-Arbitration-Controller