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
- **Archive:** The exact A8.1 testbench supplied by the user is archived at `testbench/a8_expanded_verification_tb.v`. It instantiates `forgecore_full_system` from `rtl/integration/forgecore_full_system.v`.
- **Reproducibility note:** The user-reported EDA Playground run passed. The archived source was checked against the user's pasted testbench, but this review did not rerun the simulation.


## A8.2 — Final Verification Review

- Review date: 2026-12-27.
- Scope: repository archive consistency, top-level integration source, A8.1 testbench, and verification documentation.
- Review outcome: **DOCUMENTATION UPDATES REQUIRED; no RTL changes made.**

### Confirmed archive contents

- A8.1 testbench: `testbench/a8_expanded_verification_tb.v`.
- Full-system integration design: `rtl/integration/forgecore_full_system.v`.
- Arithmetic source files are present under `rtl/arithmetic/`.
- SRAM and memory-controller source files are present under `rtl/memory/`.
- A6 integration snapshot: `verification/a6_memory_integration_snapshot.v`.

### Architecture description and limitation

The archived A7/A8 full-system RTL contains four arithmetic processing elements connected as a combinational 2×2 processing grid, with a controller that captures inputs and registers results. It is not yet a sustained, streaming systolic array with independently advancing data streams. The phrase “systolic array” in project goals should therefore be understood as an architectural exploration/roadmap item, not a claim that streaming systolic operation has been implemented and verified.

The compute controller and memory controller are separate interfaces. A7.4/A7.5 demonstrated memory transactions through the memory interface, but did not demonstrate automatic processor-result DMA or an integrated compute-to-memory transfer engine.

### Historical source archive gaps

- A4 standalone processing-element and 2×2 systolic-array source/testbench files were not found in the repository during this review. Earlier A4 pass results remain user-reported historical simulation results; the original source cannot currently be reproduced from this repository.
- A6.1 register-bank standalone source/testbench files were not found. The register bank appears inside the A6 integration snapshot, but that snapshot is not a substitute for the exact standalone A6.1 source and testbench.
- A7.2 standalone processing-array source was not separately archived. The later full-system RTL contains a 2×2 processing grid, but should not be represented as byte-for-byte recovery of the earlier A7.2 source.
- These gaps are recorded transparently. No missing historical source has been invented or silently reconstructed as the original.

### Verification evidence and boundaries

A8.1 has 4,128 checks and zero errors in the EDA Playground output supplied by the user. The checks cover exhaustive 4-bit input pairs for addition, multiplication, and MAC across the four processing elements, plus SRAM readback and reset checks. This is simulation evidence only; it does not establish physical silicon operation, timing closure, power consumption, or hardware performance.

The A8.1 testbench source was archived after the user supplied the exact text. The archived file was checked against that supplied text. This A8.2 documentation review did not rerun the testbench.

### A8.2 conclusion

A8.1's reported simulation result and its exact supplied testbench are now documented and archived. The main remaining review limitations are the historical A4/A6.1/A7.2 source gaps and the distinction between the current 2×2 processing grid and a true sustained streaming systolic array. No RTL was modified during A8.2.


## A4.3 — 2×2 Systolic Array Reset Recovery

- Test ID: `FORGECORE-A1_RESET_RECOVERY_VERIFICATION_V2`
- Date: 2026-12-28
- Simulator: Icarus Verilog (EDA Playground)
- Compile options: `-Wall -g2012`
- Testbench: `testbench/a4_reset_recovery_tb.v`
- RTL: `rtl/systolic/forgecore_systolic_array_2x2.v`
- Result: **PASS — user-reported simulation output**
- Errors: **0**
- Coverage: initial reset checks, first matrix operation, reset between matrix operations, and a second matrix operation after reset.
- Matrix 1: A = [[1, 2], [3, 4]], B = [[5, 6], [7, 8]], expected C = [[19, 22], [43, 50]].
- Matrix 2: A = [[2, 9], [7, 3]], B = [[4, 11], [6, 5]], expected C = [[62, 67], [46, 92]].
- The user supplied the EDA Playground output on 2026-12-28 at 10:26:16 UTC. It reported `Errors: 0` and `RESET RECOVERY TEST PASSED`.
- **Evidence boundary:** This is a user-reported simulation result, not an independent rerun or physical-hardware test. The archived RTL and testbench are the supplied versions used for this run.
- Full captured output: `verification/a4_reset_recovery_verification.md`.

## A4.1 — 2×2 Systolic Array Four-Case Matrix Verification

- Test name: `FORGECORE-A1 2×2 Systolic Array — Four-Case Matrix Multiplication Verification (v1.0)`
- Simulator: Icarus Verilog (EDA Playground)
- Compile options: `-Wall -g2012`
- Cases: 4
- Errors: 0
- Result: **PASS — user-reported simulation output**
- Coverage: standard matrix multiplication, zero matrix, diagonal multiplication, and mixed-value multiplication.
- Expected outputs:
  - Case 1: A = [[1, 2], [3, 4]], B = [[5, 6], [7, 8]], C = [[19, 22], [43, 50]].
  - Case 2: zero-valued inputs, all outputs zero.
  - Case 3: diagonal inputs with 15-valued diagonal elements, C = [[225, 0], [0, 225]].
  - Case 4: A = [[2, 9], [7, 3]], B = [[4, 11], [6, 5]], C = [[62, 67], [46, 92]].
- The user reported `Test cases executed: 4`, `Total errors: 0`, and `ALL TESTS PASSED` in EDA Playground.
- **Evidence boundary:** User-reported simulation only; not an independent rerun or physical-hardware test.
- **Source limitation:** The exact historical testbench source was not available during this archive update. A reconstructed testbench had been discussed, so the repository does not claim to contain the exact original testbench.
- Full record: `verification/a4_four_case_matrix_verification.md`.



## V3 — Final Acceptance Testbench Simulation

- Date: 2026-12-28
- Testbench: `testbench/forgecore_final_acceptance_v3_tb.sv`
- RTL: `rtl/systolic/forgecore_systolic_array_2x2.v`
- Simulator: Icarus Verilog 12.0, compiled with `-g2012 -Wall`.
- Execution: GitHub Actions workflow `.github/workflows/forgecore-v3-simulation.yml`.
- Workflow run: [Run #1](https://github.com/GoldEldor/FORGECORE-A1/actions/runs/52393413753).
- Overall result: **PASS** — compile, all six positive modes, and both expected-failure tests completed successfully.

### Positive-mode results

| Mode | Coverage | Cycles | Checks | Errors |
|---:|---|---:|---:|---:|
| 0 | Clear recovery | 9 | 21 | 0 |
| 1 | Reset recovery | 9 | 21 | 0 |
| 2 | Two-tile zero-bubble stream | 10 | 18 | 0 |
| 3 | Zero-to-maximum boundary sweep | 10 | 21 | 0 |
| 4 | Asymmetric/half-valid handshake cases | 10 | 15 | 0 |
| 5 | PRNG zero-bubble stream, 16 tiles, seed 12345 | 52 | 115 | 0 |

All positive modes ran with `+FULL_WHITEBOX=1`.

### Negative-test results

- `+MODE=0 +FAULT_CLEAR=1`: correctly failed after detecting the retained accumulator value and incorrect output.
- `+MODE=2 +WRONG_GOLDEN=1`: correctly failed after detecting the deliberately incorrect c11 expected value.

### Evidence boundary and limitations

This is an independently executed RTL simulation in GitHub Actions, not physical-hardware verification. Mode 4 checks half-valid input cases; its current implementation does not exhaustively test every possible simultaneous valid/last mismatch pattern. Mode 5 was exercised with 16 tiles and one deterministic seed; this is not exhaustive PRNG coverage. The V2.1 acceptance testbench remains archived separately and was not modified by this V3 run.


### V3 negative-test exit-code confirmation

- Follow-up workflow run: [Run #2](https://github.com/GoldEldor/FORGECORE-A1/actions/runs/52393876583).
- The workflow was tightened to capture and assert each simulator process exit code exactly.
- `+MODE=0 +FAULT_CLEAR=1`: **exit code 1**.
- `+MODE=2 +WRONG_GOLDEN=1`: **exit code 1**.
- Both exact values were observed in the GitHub Actions job log, and the assertion step completed successfully.
