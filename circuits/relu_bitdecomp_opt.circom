pragma circom 2.2.2;

// ReLU Circuit: Bit Decomposition Optimized Approach
// Constraint count: b + 2, b=8 expected: 10 constraints
// Test vectors: x=5 → out=5, x=-3 → out=0, x=-128 → out=0, x=127 → out=127

template ReLU_BitDecompOpt(b) {
    signal input x;
    signal output y;

    // Bit decomposition: 1 constraint for the linear combination
    signal bits[b];
    var accumulator = 0;
    for (var i = 0; i < b; i++) {
        // Witness generation: extract each bit from two's complement representation
        // x + (1 << (b-1)) converts signed to non-negative two's complement
        bits[i] <-- ((x + (1 << (b-1))) >> i) & 1;
        accumulator += (1 << i) * bits[i];
    }
    // Single constraint: verify the decomposition
    x + (1 << (b-1)) === accumulator;

    // Bit assertions: b constraints (each bit must be 0 or 1)
    for (var i = 0; i < b; i++) {
        bits[i] * (bits[i] - 1) === 0;
    }

    // Optimized output computation: 1 constraint (sign extraction folded in)
    // y = bits[b-1] * x
    // - If x >= 0: bits[b-1] = 1 → y = 1 * x = x
    // - If x < 0: bits[b-1] = 0 → y = 0 * x = 0
    y <== bits[b-1] * x;
}

// Default component for testing with b=8
component main = ReLU_BitDecompOpt(8);