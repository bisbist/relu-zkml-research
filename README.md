# Optimal ReLU Circuit Implementation in R1CS/Circom

## Research Question
What is the minimal constraint count for exact ReLU computation of quantized integer inputs in R1CS/Circom circuits, and how do different implementation approaches compare empirically?

## Key Finding
**The optimal exact ReLU circuit requires b+2 constraints** (where b is bit precision), achieved through optimized bit decomposition that folds sign extraction into output multiplication. All exact approaches scale linearly with bit precision, and lookup tables offer no advantage in standard R1CS without native argument support.

## Project Overview
This research provides formal and empirical comparison of ReLU activation function implementations for quantized integer inputs in R1CS/Circom. The study:

- **Corrects common theoretical misconceptions** about constraint counting in R1CS
- **Empirically validates** constraint models across b ∈ {4,6,8,10,12} with 100% accuracy
- **Identifies optimal approach** through comprehensive benchmarking
- **Provides practical guidance** for zkML compiler designers

## Project Structure
```
test-zkml/
├── circuits/                 # ReLU circuit implementations
│   ├── relu_bitdecomp_naive.circom    # Approach A naive (b+3 constraints)
│   ├── relu_bitdecomp_opt.circom      # Approach A optimized (b+2 constraints)
│   └── relu_rangecheck.circom         # Approach B range check (b+3 constraints)
├── scripts/
│   ├── compile_and_count.sh           # Compile circuits and measure constraints
│   └── verify_project.sh              # Complete project verification
├── results/
│   └── constraint_counts.csv          # Empirical constraint measurements
├── theory.md                          # Theoretical constraint derivations
├── literature_review.md               # Research context and literature analysis
├── findings.md                        # Research paper with results and analysis
└── CLAUDE.md                          # Project methodology and checkpoint tracking
```

## Dependencies
- **Circom 2.2.2+** (tested with 2.2.2)
- **snarkjs 0.7.6+** (tested with 0.7.6)
- **Bash shell** (for automation scripts)

## Quick Start

### 1. Run Complete Validation
```bash
# Verify all circuits and measure constraints
bash scripts/verify_project.sh
```

### 2. Compile and Measure Specific Circuits
```bash
# Compile all circuits and measure constraints for specific bitwidths
bash scripts/compile_and_count.sh 4 8 12
```

### 3. Manual Circuit Compilation
```bash
# Compile individual circuits
circom circuits/relu_bitdecomp_opt.circom --r1cs --sym --wasm

# Measure constraint count
snarkjs r1cs info relu_bitdecomp_opt.r1cs
```

## Key Results Summary

| Approach | b=4 | b=6 | b=8 | b=10 | b=12 | Scaling |
|----------|-----|-----|-----|------|------|---------|
| A Naive | 7 | 9 | 11 | 13 | 15 | b+3 |
| A Optimized | 6 | 8 | 10 | 12 | 14 | b+2 |
| B Range Check | 7 | 9 | 11 | 13 | 15 | b+3 |

*All 15 empirical measurements match theoretical predictions with 100% accuracy*

## Methodological Contribution

This research corrects a fundamental error in R1CS constraint counting: **linear decomposition constraints cost 1 constraint regardless of bit width**, not b constraints as commonly assumed. This insight reduces expected constraint counts by approximately b across all approaches.

## Implications for zkML

- **Prefer bit decomposition** over lookup tables in R1CS-based systems
- **Use Approach A optimized** for minimal constraint count (b+2)
- **Benchmark across bit precisions** to validate theoretical models
- **Consider polynomial approximation** only when approximation error is acceptable

## Research Artifacts

- **theory.md**: Complete constraint derivations and mathematical proofs
- **literature_review.md**: Comprehensive analysis of existing approaches
- **findings.md**: Research paper with empirical results and implications
- **constraint_counts.csv**: Raw empirical data for reproducibility

## Author
[Your name] — Independent zkML Research, 2026
Contact: [your email]

This work is part of ongoing research into verifiable ML inference systems.

## License
Research materials provided for academic use. Please cite this work when referencing the constraint count findings.