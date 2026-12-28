# Testbenches

This directory contains Verilog/SystemVerilog testbenches used to verify FORGECORE-A1 hardware modules.

## 2×2 systolic-array acceptance harnesses

- `forgecore_final_acceptance_v1_tb.sv` — archived V1 acceptance harness.
- `forgecore_final_acceptance_v2_tb.sv` — current V2 acceptance harness.

Compile one acceptance testbench at a time with the RTL source:

```sh
iverilog -Wall -g2012 -s forgecore_final_acceptance_tb \
  rtl/systolic/forgecore_systolic_array_2x2.v \
  testbench/forgecore_final_acceptance_v2_tb.sv -o tb_v2.out
```

See `verification/README.md` for modes, commands, recorded results, and evidence limitations.
