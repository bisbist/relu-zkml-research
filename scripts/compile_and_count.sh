#!/bin/bash

# compile_and_count.sh - Compile ReLU circuits and measure constraint counts
# Usage: ./compile_and_count.sh [bitwidths...] (default: 4 6 8 10 12)

set -e  # Exit on any error

# Default bitwidths to test
BITWIDTHS=${@:-4 6 8 10 12}

# Create results and build directories
mkdir -p results build

# Initialize results CSV
echo "approach,b,constraints_empirical,constraints_theoretical,match,source" > results/constraint_counts.csv

# Function to create wrapper file for a specific bitwidth
create_wrapper() {
    local approach=$1
    local circuit_filename=$2  # lowercase filename (e.g., "relu_bitdecomp_naive")
    local template_name=$3     # camelCase template name (e.g., "ReLU_BitDecompNaive")
    local b=$4

    # Read the original circuit, remove the main component line, and add our own
    grep -v "component main" "circuits/${circuit_filename}.circom" > "build/${approach}_b${b}.circom"
    echo "component main = ${template_name}($b);" >> "build/${approach}_b${b}.circom"
}

# Function to compile and count constraints for a circuit
compile_and_count() {
    local approach=$1
    local circuit_name=$2
    local wrapper_file=$3
    local b=$4
    local expected_constraints=$5

    echo "Compiling $approach with b=$b..."

    # Compile the wrapper circuit
    circom "$wrapper_file" --r1cs --sym --wasm -o build/ || {
        echo "ERROR: Failed to compile $wrapper_file"
        return 1
    }

    # Extract constraint count from R1CS info (FIXED: use basename and correct grep pattern)
    local base=$(basename "${wrapper_file%.circom}")
    local constraints=$(snarkjs r1cs info "build/${base}.r1cs" | grep "# of Constraints:" | awk '{print $NF}')

    # Check if constraint count matches expected
    local match="N"
    if [ "$constraints" -eq "$expected_constraints" ]; then
        match="Y"
    elif [ "$constraints" -le "$((expected_constraints + 2))" ] && [ "$constraints" -ge "$((expected_constraints - 2))" ]; then
        match="~"
    fi

    # Record to CSV
    echo "$approach,$b,$constraints,$expected_constraints,$match,empirical" >> results/constraint_counts.csv

    echo "  $approach b=$b: $constraints constraints (expected: $expected_constraints, match: $match)"
}

# Test each circuit for each bitwidth
for b in $BITWIDTHS; do
    echo "=== Testing bitwidth: $b ==="

    # Approach A Naive: b+3 constraints
    create_wrapper "A_naive" "relu_bitdecomp_naive" "ReLU_BitDecompNaive" "$b"
    compile_and_count "A_naive" "ReLU_BitDecompNaive" "build/A_naive_b${b}.circom" "$b" "$((b + 3))"

    # Approach A Optimized: b+2 constraints
    create_wrapper "A_opt" "relu_bitdecomp_opt" "ReLU_BitDecompOpt" "$b"
    compile_and_count "A_opt" "ReLU_BitDecompOpt" "build/A_opt_b${b}.circom" "$b" "$((b + 2))"

    # Approach B Range Check: b+3 constraints
    create_wrapper "B_range" "relu_rangecheck" "ReLU_RangeCheck" "$b"
    compile_and_count "B_range" "ReLU_RangeCheck" "build/B_range_b${b}.circom" "$b" "$((b + 3))"

    echo ""
done

# Cleanup wrapper files
rm -f build/*_b*.circom build/*.r1cs build/*.sym build/*.wasm

echo "=== Results Summary ==="
cat results/constraint_counts.csv
echo ""
echo "Constraint measurement complete. Results saved to results/constraint_counts.csv"