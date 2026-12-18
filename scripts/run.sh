#!/usr/bin/env bash

set -e

# Load Vivado environment
source ~/vivado.sh

# Navigate to project root
cd "$(dirname "$0")/.."

# Check that exactly one argument was provided
if [ "$#" -ne 1 ]; then
    echo "Usage: ./scripts/run.sh <design>"
    exit 1
fi

# Store design name
DESIGN="$1"

# Compile
echo "Compiling ${DESIGN}..."
xvlog -sv "rtl/${DESIGN}.sv" "tb/${DESIGN}_tb.sv"

# Elaborate
echo "Elaborating ${DESIGN}..."
xelab "${DESIGN}_tb" -s "${DESIGN}_sim"

# Simulate
echo "Simulating ${DESIGN}..."
xsim "${DESIGN}_sim" -runall

echo "Simulation complete."
