# A4.1 — 2×2 Systolic Array Four-Case Matrix Verification

- Test name: `FORGECORE-A1 2×2 Systolic Array — Four-Case Matrix Multiplication Verification (v1.0)`
- Stage: A4.1
- Simulator: Icarus Verilog (EDA Playground)
- Compile options: `-Wall -g2012`
- Cases reported: 4
- Errors reported: 0
- Result: **PASS — user-reported simulation output**

## Test cases

1. Standard multiplication  
   A = [[1, 2], [3, 4]]  
   B = [[5, 6], [7, 8]]  
   Expected C = [[19, 22], [43, 50]]

2. Zero matrix  
   Zero-valued inputs; expected all four outputs to be zero.

3. Diagonal multiplication  
   Diagonal inputs using 15-valued diagonal elements; expected C = [[225, 0], [0, 225]].

4. Mixed-value multiplication  
   A = [[2, 9], [7, 3]]  
   B = [[4, 11], [6, 5]]  
   Expected C = [[62, 67], [46, 92]]

## Captured result

The user reported the following final output from EDA Playground:

```text
TEST CASE 4 PASSED

FORGECORE-A1 FINAL REPORT
Test cases executed: 4
Total errors: 0
ALL TESTS PASSED
```

## Evidence boundary and archive status

- This is a user-reported simulation result, not an independent rerun and not physical-hardware validation.
- The exact historical testbench source was not available during this archive update. The testbench used for the earlier run was reconstructed during the conversation, so this record does not claim that the original source is archived.
- The archived RTL is the current repository file at `rtl/systolic/forgecore_systolic_array_2x2.v`.
- Reproducibility requires retaining or recreating the exact testbench used for the reported run and rerunning it against the archived RTL.

