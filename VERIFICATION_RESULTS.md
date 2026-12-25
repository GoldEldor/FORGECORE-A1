# FORGECORE-A1 Verification Results

## A1.1 — Full Adder

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 8
- Passed: 8
- Failed: 0
- Result: **PASS**

The testbench checked all eight combinations of `A`, `B`, and `Cin`.

The first run displayed a non-fatal warning that the design module had no explicit time unit/precision. The testbench still completed successfully.

## A1.2 — 4-bit Ripple-Carry Adder

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 512
- Passed: 512
- Failed: 0
- Result: **PASS**

The testbench exhaustively checked all combinations of two 4-bit inputs (`A`, `B`) and the carry input (`Cin`).

## A2.1 — 4-bit Unsigned Multiplier

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 256
- Passed: 256
- Failed: 0
- Result: **PASS**

The testbench checked all 256 combinations of two 4-bit unsigned inputs.

## A3.1 — 4-bit Multiply-Accumulate (MAC)

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 1,024
- Passed: 1,024
- Failed: 0
- Result: **PASS**

The testbench checked all 256 combinations of `A` and `B` with four accumulator values: 0, 1, 100, and 255. The 8-bit result uses modulo-256 wraparound when the sum exceeds 255.

## Verification summary

| Component | Tests | Errors | Result |
|---|---:|---:|---|
| Full Adder (A1.1) | 8 | 0 | PASS |
| 4-bit Ripple-Carry Adder (A1.2) | 512 | 0 | PASS |
| 4-bit Unsigned Multiplier (A2.1) | 256 | 0 | PASS |
| 4-bit MAC (A3.1) | 1,024 | 0 | PASS |
| **Total** | **1,800** | **0** | **PASS** |

## Notes

- These results were observed in EDA Playground simulation output on 2026-12-25.
- These are simulation results, not physical-hardware test results.
- A3.1 currently expresses the multiplication inside the MAC module. A later modular revision can instantiate the separately verified multiplier module.
- The next planned stage is A4 — Systolic Array, after the A3 modular design decision is completed.
