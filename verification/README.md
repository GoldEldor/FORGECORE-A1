# FORGECORE-A1 — Systolic Array Verification

Self-checking Verilog/SystemVerilog verification for the 2×2 systolic-array RTL.

**RTL:** `rtl/systolic/forgecore_systolic_array_2x2.v`  
**Testbenches:** `testbench/forgecore_final_acceptance_v1_tb.sv` and `testbench/forgecore_final_acceptance_v2_tb.sv`  
**Simulator:** Icarus Verilog (EDA Playground)

## Verification focus

- Partial-accumulator recovery through synchronous reset and clear.
- Dirty processing-element (PE) state detection.
- Generated 2×2 matrix goldens.
- Output-valid progression and unknown-value detection.
- Deliberate fault injection and non-zero `$fatal` exit paths.
- Back-to-back matrix transactions and zero-bubble input chaining.
- Boundary inputs, including all-zero and maximum unsigned 4-bit matrices.
- Optional VCD waveform capture.

## Verified results

The following are **user-reported RTL simulation results**. They have not been independently rerun as part of this repository update.

| Test | Evidence | Status |
|---|---|---|
| Reset recovery: partial `4 × 7 = 28`, reset, clean state, then fresh matrix `{19, 22, 43, 50}` | Earlier reset-recovery simulation reported 0 errors | **PASS** |
| Clear recovery: dirty PE00 accumulator `28`, clear, PE state clean, then fresh matrix | Earlier clear-recovery simulation reported 0 errors | **PASS** |
| Negative clear-fault test: clear withheld; dirty accumulator and incorrect `c00` detected; `$fatal` exit 1 | Earlier CR4 negative-test simulation | **EXPECTED FAILURE DETECTED** |
| V2 MODE 0: clear recovery | 9 cycles, 7 checks, 0 errors; `FORGECORE-A1 FINAL ACCEPTANCE V2 PASSED` | **PASS** |
| Earlier two-matrix back-to-back test | Passed with an idle clock cycle between matrix transactions | **PASS — NOT ZERO-BUBBLE** |
| V2 MODE 1: reset recovery | V2 rerun not yet recorded | **PENDING** |
| V2 MODE 2: zero-bubble chained matrices | V2 rerun not yet recorded | **PENDING** |
| V2 MODE 3: chained zero and all-15 boundary matrices | V2 rerun not yet recorded | **PENDING** |

A prior back-to-back pass with an idle clock cycle must not be described as proof of zero-bubble streaming. V2 MODE 2 is the dedicated zero-bubble test and remains pending until its own output is recorded. MODE 2 deliberately does not drain the pipeline before checking state: PE11 retains the final second-matrix forwarding values at the end of beat 7, so a clean-zero assertion there would be incorrect.

## Acceptance harness

V2 is a single-root, plusarg-driven testbench with these modes:

| Plusarg | Purpose |
|---|---|
| `+MODE=0` | Clear recovery |
| `+MODE=1` | Reset recovery |
| `+MODE=2` | Two chained matrices with zero-bubble input launch |
| `+MODE=3` | Zero matrix chained into maximum 4-bit matrix |
| `+FAULT_CLEAR=1` | Deliberately withhold clear in MODE 0 |
| `+WRONG_GOLDEN=1` | Deliberately corrupt expected c11 |
| `+FULL_WHITEBOX=1` | Check recovery state in MODE 0/1 and PE11's terminal forwarding latch in MODE 2 |
| `+VCD=1` | Write `forgecore_acceptance.vcd` |

### Compile V2

Run from the repository root:

```sh
iverilog -Wall -g2012 -s forgecore_final_acceptance_tb \
  rtl/systolic/forgecore_systolic_array_2x2.v \
  testbench/forgecore_final_acceptance_v2_tb.sv -o tb_v2.out
```

### Run V2 modes

```sh
vvp tb_v2.out +MODE=0 +FULL_WHITEBOX=1
vvp tb_v2.out +MODE=1 +FULL_WHITEBOX=1
vvp tb_v2.out +MODE=2 +FULL_WHITEBOX=1
vvp tb_v2.out +MODE=3 +FULL_WHITEBOX=1 +VCD=1
```

### Negative-path checks

These runs are expected to terminate with a non-zero exit because the testbench deliberately injects a fault:

```sh
vvp tb_v2.out +MODE=0 +FAULT_CLEAR=1
vvp tb_v2.out +MODE=0 +WRONG_GOLDEN=1
```

Compile either V1 or V2 as a separate testbench. Both historical versions use the same top-module name, so do not compile both files into the same simulation.

## Evidence boundary

A passing testbench demonstrates the behavior exercised in RTL simulation only. It does not establish FPGA operation, physical silicon correctness, timing closure, power consumption, or hardware performance. V2 MODE 1–3 remain pending until their corresponding simulation outputs are captured.
