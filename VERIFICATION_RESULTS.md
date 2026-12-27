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

## A3.1 — 4-bit Multiply-Accumulate (Initial Version)

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 1,024
- Passed: 1,024
- Failed: 0
- Result: **PASS — preliminary implementation**

This version expressed multiplication directly inside the MAC module. It was successfully tested before the modular revision.

## A3.2 — 4-bit Multiply-Accumulate (Modular Version)

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Test cases: 1,024
- Passed: 1,024
- Failed: 0
- Result: **PASS — verified**

This is the modular MAC implementation. It instantiates the separately verified A2.1 `multiplier_4bit` module and adds the accumulator to its product.

The testbench checked all 256 combinations of `A` and `B` with four accumulator values: 0, 1, 100, and 255. The 8-bit result uses modulo-256 wraparound when the sum exceeds 255.

## Verification summary

| Component | Tests | Errors | Result |
|---|---:|---:|---|
| Full Adder (A1.1) | 8 | 0 | PASS |
| 4-bit Ripple-Carry Adder (A1.2) | 512 | 0 | PASS |
| 4-bit Unsigned Multiplier (A2.1) | 256 | 0 | PASS |
| 4-bit MAC (A3.2 modular) | 1,024 | 0 | PASS |
| **Final component total** | **1,800** | **0** | **PASS** |

The initial A3.1 MAC test and the A3.2 modular retest were both executed successfully. Including both MAC runs, the cumulative number of test executions recorded is 2,824; the final component summary above counts the verified final implementation once.

## Notes

- These results were observed in EDA Playground simulation output on 2026-12-25.
- These are simulation results, not physical-hardware test results.
- A3.2 is the current MAC implementation and reuses the A2.1 multiplier module.
- The next planned stage is A4 — Systolic Array.


## A6.1 — Register Bank

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 22
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Source files: Not yet archived in this repository; the exact tested design and testbench need to be recovered before this stage can be reproduced from GitHub.

## A6.2 — SRAM-Style Memory

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 33
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/memory/sram_16x8.v`
- Testbench: `testbench/sram_16x8_tb.v`
- Configuration: 16 locations × 8 bits; synchronous writes and asynchronous reads.

## A6.3 — Read/Write Controller

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 5
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/memory/memory_controller.v`
- Testbench: `testbench/memory_controller_tb.v`
- The controller captures a request, performs a memory access, and signals completion.

## A6 verification note

These are simulation results reported from EDA Playground, not physical-hardware results. A6.1's source code is not yet archived, so its test result is recorded but not yet independently reproducible from this repository.


## A6.4 — Memory Integration

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 10
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design snapshot: `verification/a6_memory_integration_snapshot.v`
- The integrated top-level module connects the memory controller/SRAM and a 4 × 8-bit register bank.

## A6.5 — Final Memory Verification

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 62
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Testbench: `testbench/a6_memory_final_tb.v`
- Coverage included writes and reads across all 16 SRAM addresses, overwrite behavior, register writes and retention, and reset checks for all memory addresses and registers.

## A6 verification summary

| Stage | Tests | Errors | Result |
|---|---:|---:|---|
| A6.1 Register Bank | 22 | 0 | PASS (source not yet archived) |
| A6.2 SRAM-Style Memory | 33 | 0 | PASS |
| A6.3 Read/Write Controller | 5 | 0 | PASS |
| A6.4 Memory Integration | 10 | 0 | PASS |
| A6.5 Final Memory Verification | 62 | 0 | PASS |
| **Reported A6 total** | **132** | **0** | **PASS** |

The A6.1 source remains unavailable in the repository, so its reported result is not yet independently reproducible from the archived source. A6.4/A6.5 results are simulation results, not physical-hardware test results.

## A7.1 — Arithmetic Processing Core

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Tests: 13
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/arithmetic/forgecore_arithmetic_core.v`
- Testbench: `testbench/a7_arithmetic_core_tb.v`
- Coverage: addition (including carry cases), multiplication, multiply-accumulate, and invalid operation handling.
- The A7.1 integration file is a self-contained simulation version that includes its arithmetic submodules. It is not a byte-for-byte copy of the separately archived A1–A3 module implementations.
- These results are simulation results, not physical-hardware test results.


## A7.3 — Control Unit Integration

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Tests: 34
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/integration/forgecore_controlled_system.v`
- Testbench: `testbench/a7_control_integration_tb.v`
- Coverage: controller reset checks; controlled 2×2 multiplication, addition (including carry), multiply-accumulate, and invalid-operation handling.
- The user supplied the successful EDA Playground output on 2026-12-27. The output included a non-fatal inherited-timescale warning; simulation completed with 34 tests and 0 errors.
- This is a simulation result, not a physical-hardware test result.


## A7.2 — Processing Array Integration

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Tests: 32
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Coverage: 2×2 processing array addition, multiplication, MAC, and invalid-operation cases.
- Note: The A7.2 source was not archived as a separate file. The later A7.4 full-system RTL includes a 2×2 processing array implementation; it is an integration reconstruction, not a claim of byte-for-byte recovery of the earlier A7.2 source.

## A7.4 — Full System Integration

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Tests: 12
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/integration/forgecore_full_system.v`
- Coverage: initial reset, 2×2 multiplication, storing processor results in SRAM, SRAM readback, memory overwrite, and memory reset.
- The user supplied the successful EDA Playground output on 2026-12-27.

## A7.5 — Final ForgeCore Verification

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Tests: 35
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/integration/forgecore_full_system.v`
- Testbench: `testbench/a7_final_verification_tb.v`
- Coverage: addition and carry, multiplication, MAC, invalid operation, input capture, busy-start handling, output stability, memory write/read interaction, and final reset.
- The first A7.5 run found an incorrect expected carry value in the testbench. The expected carry for 15 + 8 was corrected from 0 to 1. The subsequent user-reported run passed all 35 checks with 0 errors.
- The output included a non-fatal inherited-timescale warning. This is a simulation result, not a physical-hardware test result.

## A7 verification summary

| Stage | Tests | Errors | Result |
|---|---:|---:|---|
| A7.1 Arithmetic Core | 13 | 0 | PASS |
| A7.2 Processing Array | 32 | 0 | PASS (source not separately archived) |
| A7.3 Control Integration | 34 | 0 | PASS |
| A7.4 Full System Integration | 12 | 0 | PASS |
| A7.5 Final Verification | 35 | 0 | PASS |
| **A7 total across separate testbench runs** | **126** | **0** | **PASS** |

The 126 figure is the sum of checks from five separate stage-specific simulation runs; it is not a count of unique end-to-end assertions. All A7 results are simulation results, not physical-hardware test results.

## A8.1 — Expanded System Verification

- Simulator: Icarus Verilog 12.0 (EDA Playground)
- Compile options: `-Wall -g2012`
- Tests: 4,128
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Design: `rtl/integration/forgecore_full_system.v`
- Coverage:
  - Exhaustive addition across all 256 pairs of 4-bit inputs, checking four processing-element results and four carry outputs per pair (2,048 checks).
  - Exhaustive multiplication across all 256 pairs, checking four processing-element results per pair (1,024 checks).
  - Exhaustive MAC across all 256 pairs with four accumulator values, checking four processing-element results per pair (1,024 checks).
  - SRAM write/read coverage across all 16 addresses and reset verification (32 checks).
- The user supplied the successful EDA Playground output on 2026-12-27: 4,128 tests, 0 errors, and `ALL TESTS PASSED`. Simulation finished at 24,525,000 (1ps).
- This is a simulation result, not a physical-hardware test result.
- **Archive note:** The exact A8.1 testbench source still needs to be added to `testbench/`. The result is recorded here from the user's run; the source has not been reconstructed or substituted.
