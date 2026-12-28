# A4.2 — Back-to-Back Matrix Verification

**Test ID:** `FORGECORE-A1_BACK_TO_BACK_STREAMING_VERIFICATION_V1`  
**Language:** SystemVerilog and Verilog  
**Date:** 2026-12-28  
**Status:** PASS (simulation)

## 1. Objective

Verify that the FORGECORE-A1 2×2 matrix-processing design can complete two consecutive matrix operations in one simulation run, without resetting or clearing the design between the two operations.

This test checks transaction-to-transaction operation. An idle clock cycle separates the two matrix transactions, so this is **not** a zero-gap or uninterrupted input-streaming test.

## 2. Target Design

- Project: FORGECORE-A1
- Processing structure: 2×2 matrix-processing / systolic-array design
- Verification type: RTL simulation
- Simulator: Icarus Verilog

## 3. Matrix 1

Inputs:

```text
A1 = [[1, 2],
      [3, 4]]

B1 = [[5, 6],
      [7, 8]]
```

Expected result:

```text
C1 = A1 × B1
   = [[19, 22],
      [43, 50]]
```

**Result:** PASS — the expected matrix-1 outputs were reported valid and matched the expected values.

## 4. Matrix 2

Inputs:

```text
A2 = [[2, 9],
      [7, 3]]

B2 = [[4, 11],
      [6, 5]]
```

Expected result:

```text
C2 = A2 × B2
   = [[62, 67],
      [46, 92]]
```

**Result:** PASS — the expected matrix-2 outputs were reported valid and matched the expected values.

## 5. Valid-Signal Observation

The test monitored the output-valid progression. The recorded valid masks were:

| Observation | Valid mask |
| --- | --- |
| Initial / no output valid | `0000` |
| First output valid | `0001` |
| Middle outputs valid | `0110` |
| Final output valid | `1000` |

These masks record the observed progression of the four output-valid positions during a matrix operation.

## 6. Reset and Clear Conditions

- An initial reset was applied before the first matrix operation.
- Matrix 1 was processed.
- An idle clock cycle separated the two matrix transactions.
- No reset or clear was applied between Matrix 1 and Matrix 2.
- Matrix 2 was then processed in the same simulation run.

The successful second transaction is the key check that the design can continue to process a new matrix after the first transaction without an intervening reset or clear.

## 7. Simulation Result

**Simulator:** Icarus Verilog  
**Overall result:** PASS  
**Reported errors:** 0

The simulation reported:

```text
BACK-TO-BACK STREAMING TEST PASSED
Errors: 0
```

## 8. Conclusion and Limitations

The simulation passed for two consecutive 2×2 matrix operations. Both sets of expected output values matched, and the second operation completed without resetting or clearing the design between transactions.

This result demonstrates the tested RTL behavior in simulation only. It does not, by itself, establish FPGA or silicon hardware operation, timing closure, or performance under continuous zero-gap streaming. The test included an idle clock cycle between matrix transactions.
