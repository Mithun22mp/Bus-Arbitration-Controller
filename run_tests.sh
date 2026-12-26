#!/usr/bin/env bash

set -euo pipefail

mkdir -p simulation

echo "======================================"
echo " BUS ARBITRATION CONTROLLER"
echo " COMPLETE VERIFICATION"
echo "======================================"

echo
echo "[1/4] Fixed-priority arbitration"

iverilog -g2012 -Wall \
    -o simulation/fixed_priority.vvp \
    src/fixed_priority_arbiter.v \
    testbench/fixed_priority_arbiter_tb.v

vvp simulation/fixed_priority.vvp

echo
echo "[2/4] Round-robin fairness"

iverilog -g2012 -Wall \
    -o simulation/round_robin_fairness.vvp \
    src/round_robin_arbiter.v \
    testbench/round_robin_fairness_tb.v

vvp simulation/round_robin_fairness.vvp

echo
echo "[3/4] Round-robin exhaustive verification"

iverilog -g2012 -Wall \
    -o simulation/round_robin_exhaustive.vvp \
    src/round_robin_arbiter.v \
    testbench/round_robin_exhaustive_tb.v

vvp simulation/round_robin_exhaustive.vvp

echo
echo "[4/4] Round-robin dynamic verification"

iverilog -g2012 -Wall \
    -o simulation/round_robin_dynamic.vvp \
    src/round_robin_arbiter.v \
    testbench/round_robin_dynamic_tb.v

vvp simulation/round_robin_dynamic.vvp

echo
echo "======================================"
echo " ALL FOUR TESTBENCHES PASSED"
echo " VERIFICATION COMPLETED SUCCESSFULLY"
echo "======================================"
