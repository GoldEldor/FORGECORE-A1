# FORGECORE-A1 TPU

## Rebuild, Verification and Architecture Improvement Guide

### 1. Project Objective

FORGECORE-A1 is an experimental hardware accelerator design written in Verilog.

The objective is to rebuild, improve and verify the architecture while maintaining compatibility with its existing modules.

### 2. Mandatory Testing Rule

> All existing code and all newly added or modified code must be tested using Icarus Verilog before it is treated as verified.

No module should be marked as verified until its testbench passes and the result has been recorded.

### 3. Rebuilding the Existing Design

Before rebuilding:

1. Inspect the GitHub repository.
2. Identify all existing Verilog modules.
3. Identify each module's dependencies and interfaces.
4. Locate the corresponding testbenches.
5. Preserve existing working code.
6. Create a backup before making changes.

Rebuild and test modules individually before integrating them.

### 4. Core Architecture

The existing project includes:

- Full Adder
- 4-bit Adder
- 4-bit Multiplier
- Multiply-Accumulate (MAC)
- Processing Elements
- 2×2 Processing Grid
- Compute Controller
- SRAM Memory
- Memory Controller
- Integrated System

Do not replace existing modules without inspecting their interfaces and dependencies.

### 5. Developing a Better TPU

The improved architecture should investigate the following features.

**A. Processing Architecture**

- Expand processing capabilities.
- Investigate scalable processing grids.
- Improve parallel computation.
- Investigate sustained streaming data processing.

**B. Memory Architecture**

- Improve memory access.
- Investigate efficient data movement.
- Develop a compute-to-memory transfer mechanism.
- Test memory-controller integration.

**C. Control Architecture**

- Improve processing coordination.
- Investigate independent processing-element control.
- Improve scheduling and resource management.

**D. Performance**

- Reduce unnecessary operations.
- Investigate pipeline improvements.
- Measure simulation performance.
- Evaluate resource usage during synthesis.

### 6. Verification Procedure

Each development stage must follow this process:

1. Write or modify the Verilog code.
2. Create or update its testbench.
3. Compile using Icarus Verilog.
4. Run the simulation using VVP.
5. Inspect the output and check for errors.
6. Fix any problems found.
7. Repeat the tests.
8. Record the final result.

Example commands:

```bash
iverilog -o test_output module.v testbench.v
vvp test_output
```

These are illustrative commands. Confirm the actual source filenames, dependencies and testbench top module before running them.

### 7. Integration

After individual modules pass their tests:

1. Connect compatible modules.
2. Verify signal connections and interfaces.
3. Run integration testbenches.
4. Check reset behaviour.
5. Check data flow between modules.
6. Record integration results.

### 8. Regression Testing

Whenever a module is changed:

1. Run its own testbench.
2. Run relevant integration testbenches.
3. Re-run the existing test suite when practical.
4. Compare the new results with the previous recorded results.
5. Investigate any newly failing tests before accepting the change.

Regression testing means re-running earlier tests to check that a new change has not broken existing functionality.

### 9. Future Hardware Development

Once the RTL design is stable:

- Investigate FPGA synthesis.
- Add target-board constraints when a target board is selected.
- Evaluate timing.
- Estimate hardware resource usage.
- Investigate physical implementation.

Simulation success does not prove that a physical chip works.

### 10. Verification Status

Every module should have one of these statuses:

- `NOT_STARTED`
- `IN_DEVELOPMENT`
- `SIMULATION_PENDING`
- `SIMULATION_PASSED`
- `SIMULATION_FAILED`
- `SYNTHESIS_PENDING`
- `SYNTHESIS_PASSED`

Only use `SIMULATION_PASSED` when an actual successful Icarus Verilog simulation has been recorded.

Only use `SYNTHESIS_PASSED` when an actual synthesis run has completed successfully and its result has been recorded.

### 11. Final Objective

Build a more capable, scalable and verifiable FORGECORE-A1 accelerator while preserving the existing project's history and reproducibility.

## Important Information

- This guide establishes the development plan.
- Never overwrite or delete existing code without checking its purpose, confirming the change is safe, and creating a backup first.
- Always create backups before significant modifications.
- Never claim that code has passed testing without actual simulation results.
- Explain technical terms when they may be unfamiliar to the reader.
- Use simple English wherever possible.
- If a reader does not understand a technical term, provide a short definition.
- Preserve existing project files and document any changes.
- Do not claim that a simulated design is a finished physical TPU.
- Ask for clarification when an instruction is unclear rather than guessing.
