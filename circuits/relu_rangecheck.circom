pragma circom 2.2.2;

// ReLU Circuit: Range Check Approach
// Constraint count: b + 3, b=8 expected: 11 constraints
// Test vectors: x=5 → out=5, x=-3 → out=0, x=-128 → out=0, x=127 → out=127

template ReLU_RangeCheck(b) {
    signal input x;
    signal output y;

    // Decompose the shifted value: 1 constraint for the linear combination
    signal bits[b];
    var accumulator = 0;
    for (var i = 0; i < b; i++) {
        // Witness generation: extract each bit from the shifted value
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

    // Sign extraction: 1 constraint
    // In the shifted representation:
    // - If original x >= 0: x_shifted >= 2^(b-1) → MSB (bit[b-1]) = 1 → s = 0
    // - If original x < 0: x_shifted < 2^(b-1) → MSB (bit[b-1]) = 0 → s = 1
    signal s;
    s <== 1 - bits[b-1];

    // Output computation: 1 constraint
    // y = (1 - s) * x  [if s=0 (positive), y=x; if s=1 (negative), y=0]
    y <== (1 - s) * x;
}

// Default component for testing with b=8
component main = ReLU_RangeCheck(8);