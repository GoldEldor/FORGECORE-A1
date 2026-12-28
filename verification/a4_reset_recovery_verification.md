# A4 Reset Recovery Verification

- Test ID: `FORGECORE-A1_RESET_RECOVERY_VERIFICATION_V2`
- Date: 2026-12-28
- Simulator: Icarus Verilog (EDA Playground)
- Compile command: `iverilog -Wall -g2012 design.sv testbench.sv && vvp a.out`
- Testbench: `testbench/a4_reset_recovery_tb.v`
- RTL: `rtl/systolic/forgecore_systolic_array_2x2.v`
- User-reported result: **PASS**
- Errors: **0**

## Test sequence

1. Apply initial reset and check that all result-valid signals and result outputs are cleared.
2. Process Matrix 1.
   - A = [[1, 2], [3, 4]]
   - B = [[5, 6], [7, 8]]
   - Expected C = [[19, 22], [43, 50]]
3. Assert reset between matrix operations and check that all result-valid signals and result outputs are cleared.
4. Process Matrix 2 after reset.
   - A = [[2, 9], [7, 3]]
   - B = [[4, 11], [6, 5]]
   - Expected C = [[62, 67], [46, 92]]

## Captured simulation output

```text
[2026-12-28 10:26:16 UTC] iverilog '-Wall' '-g2012' design.sv testbench.sv  && unbuffer vvp a.out
INITIAL RESET TEST
MATRIX 1 TEST
SECOND RESET TEST
MATRIX 2 AFTER RESET

==============================
RESET RECOVERY FINAL REPORT
==============================
Errors: 0
RESET RECOVERY TEST PASSED
testbench.sv:248: $finish called at 126000 (1ps)
Done
```

## Evidence boundary

This is the simulation output supplied by the user from EDA Playground. The archive records that reported run; it does not claim an independent rerun in this repository or physical-hardware validation.
