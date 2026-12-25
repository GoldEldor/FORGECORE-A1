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

## Verification summary

| Component | Tests | Errors | Result |
|---|---:|---:|---|
| Full Adder (A1.1) | 8 | 0 | PASS |
| 4-bit Ripple-Carry Adder (A1.2) | 512 | 0 | PASS |
| **Total** | **520** | **0** | **PASS** |

## Notes

- These results were observed in EDA Playground simulation output on 2026-12-25.
- These are simulation results, not physical-hardware test results.
- The next planned stage is A2 — Multiplier.
