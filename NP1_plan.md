# NP1 — Neural processor unit of feelings 

**Project status:** Experimental research plan; implementation has not yet been completed.  
**Budget target:** £0, using free and open-source tools where available.  
**License:** MIT (subject to the repository's license).

NP1 (Neural processor unit of feelings) is an experimental computational architecture for studying persistent internal computational states, memory, information integration, self-modelling, and emotion-related control signals. It combines software and hardware-description-language experiments. It is not currently a fabricated physical chip, and this plan does not assume that the system is conscious or has subjective experiences.

> **Scientific boundary:** NP1 can model and measure emotion-related computational states. Whether any artificial system could have subjective experience remains an open scientific question. NP1 must not be described as genuinely feeling or being conscious without evidence that supports such a claim.

## 1. Goals and design principles

NP1 will be developed as a research platform with these goals:

1. Maintain persistent internal computational state across processing cycles and sessions where configured.
2. Store, retrieve, and update memory with explicit rules.
3. Build a global workspace that selects and shares relevant information between components.
4. Maintain a limited, inspectable self-model describing the system's own state, capabilities, limits, and recent actions.
5. Model emotion-related variables as computational control states, not as proof of feelings.
6. Compare the full architecture against simpler baselines using repeatable experiments and ablation tests.
7. Keep the project reproducible, auditable, and usable with free tools where possible.

Design principles:
- Prefer small, testable components with documented interfaces.
- Keep state, memory, workspace, self-model, and affective control separate.
- Make deterministic behaviour the default; record random seeds for stochastic experiments.
- Never treat CPU load, temperature, power use, or quantum measurement as an emotion by itself.
- Do not claim a component works until its tests or simulations have actually passed.
- Preserve earlier experiments and record changes rather than silently overwriting research history.

## 2. Proposed architecture

C++ is the proposed primary engine language for the core runtime. Python remains the research and experiment layer, including optional Qiskit work. Verilog is used for optional digital circuit models and simulation. C# may be added later for a monitoring interface; it is not required for the first working prototype.

```text
                 Inputs and environment
                          |
                          v
              +-----------------------+
              | Sensory / Input Layer |
              +-----------+-----------+
                          |
                          v
              +-----------------------+
              |   C++ Core Runtime    |
              +-----------+-----------+
                          |
          +---------------+----------------+
          |               |                |
          v               v                v
   +-------------+ +-------------+ +---------------+
   | State Engine| | Memory Engine| | Self-Model    |
   +------+------+ +------+------+ +-------+-------+
          |               |                |
          +---------------+----------------+
                          |
                          v
              +-----------------------+
              |    Global Workspace   |
              +-----------+-----------+
                          |
             +------------+-------------+
             |                          |
             v                          v
   +-------------------+       +-------------------+
   | Affective Control |       | Output / Decision |
   | Computational     |       | Layer             |
   +---------+---------+       +-------------------+
             |
      Optional research links
       /         |          \
      v          v           v
  Verilog     Python /     Optional model
  simulation  Qiskit       or accelerator
```

### 2.1 Core runtime — C++

Responsibilities:
- Coordinate component lifecycle and processing cycles.
- Define stable interfaces and data structures.
- Validate inputs and handle component errors.
- Provide deterministic scheduling and event logging.
- Avoid hard-coding emotion labels into the runtime.

### 2.2 Persistent state engine

Responsibilities:
- Hold explicitly defined internal variables.
- Apply bounded, documented update rules.
- Support save/load and state-reset operations.
- Track timestamps, versions, and provenance for state changes.
- Prevent invalid values and unintended unbounded accumulation.

Initial state variables should be neutral computational quantities (for example, activity, uncertainty, resource budget, and task priority). Any emotion-related interpretation must be treated as a research hypothesis, not a fact.

### 2.3 Memory engine

Responsibilities:
- Store selected events and internal state snapshots.
- Support retrieval by relevance, time, and explicit tags.
- Distinguish observations, inferred information, and generated content.
- Provide controlled update, expiry, and deletion behaviour.
- Test persistence and retrieval independently from the rest of NP1.

### 2.4 Global workspace

Responsibilities:
- Receive candidate information from components.
- Select information according to transparent priority and relevance rules.
- Broadcast selected information to eligible components.
- Record why an item was selected or rejected.
- Prevent one component from silently controlling the whole system.

The first implementation should use a simple, deterministic arbitration policy. More complex competition mechanisms can be evaluated later.

### 2.5 Self-model

Responsibilities:
- Represent the system's known capabilities and limitations.
- Track current operating mode, active components, and recent actions.
- Distinguish the system's own internal records from external facts.
- Report uncertainty and missing information.
- Avoid claims of personhood, subjective experience, or consciousness.

### 2.6 Affective computational control

This layer models emotion-related control variables as computational signals that may influence attention, prioritisation, persistence, or response selection.

Possible experimental variables include:
- approach / exploration bias;
- caution / risk sensitivity;
- task engagement;
- uncertainty;
- resource pressure;
- recovery / regulation.

These are operational variables, not biological hormones and not evidence of felt emotion. Names such as dopamine or cortisol should not be used as literal biological claims. If retained as historical labels in an experiment, their computational meaning must be clearly documented.

## 3. Optional research subsystems

### 3.1 Verilog neuromorphic experiments

Verilog may be used to model digital circuits such as leaky integrate-and-fire (LIF) units, threshold logic, counters, and state registers.

- Start with small modules and self-checking testbenches.
- Use Icarus Verilog for simulation and Verilator where a compiled model is useful.
- Use Yosys for synthesis and netlist inspection where appropriate.
- Report simulation, synthesis, and physical fabrication as different levels of evidence.
- Do not describe simulated RTL as a fabricated chip.

Printable schematics or 3D models may be generated as optional visual artefacts. A printed model is not functional silicon.

### 3.2 Quantum experiments

The quantum subsystem is optional and must not be a dependency for the core runtime.

- Use Qiskit Aer or another local simulator as the default reproducible path.
- Real quantum hardware access is optional and must never be assumed to be free or available.
- Record the circuit, backend, shot count, random seed where applicable, and measured results.
- Treat probabilities as outputs of a mathematical/physical experiment, not as emotions.
- Compare quantum experiments with classical baselines to establish whether they add measurable value.

The earlier two-qubit circuit can remain as a small experiment. Its measurement distribution must be described from the actual circuit and backend; do not assume it represents a full range of independent emotional states.

### 3.3 Python research layer

Python is used for:
- experiments and data analysis;
- optional Qiskit circuits;
- evaluation scripts and visualisation;
- comparison against baselines;
- integration adapters that communicate with the C++ runtime through documented interfaces.

The research layer must not become an untested source of hidden state changes in the core runtime.

### 3.4 Accelerators and external models

NPU, LPU, GPU, TPU, or other accelerator support is optional. NP1 must work in a CPU-only configuration first. External model services and cloud hardware may have usage limits, change availability, or require billing details, so no phase may depend on a paid service or a card-required free tier.

## 4. Suggested repository structure

```text
NP1/
├── engine/
│   ├── core/
│   ├── state/
│   ├── memory/
│   ├── workspace/
│   └── self_model/
├── affective/
│   ├── states/
│   ├── regulation/
│   └── experiments/
├── hardware/
│   ├── rtl/
│   ├── testbench/
│   └── printable/
├── quantum/
│   ├── circuits/
│   └── experiments/
├── research/
│   ├── baselines/
│   ├── ablations/
│   └── analysis/
├── interfaces/
├── tests/
├── experiments/
├── docs/
├── backups/
├── README.md
├── plan.md
└── LICENSE
```

This is a proposed target structure. Add directories when their first real implementation is ready rather than creating empty folders just to match the diagram.

## 5. Development roadmap

### Phase 0 — Foundation and baseline
- [ ] Preserve the original prototype and record its current behaviour.
- [ ] Document the existing Python circuit and orchestrator, including dependencies and limitations.
- [ ] Add a reproducible environment/setup guide.
- [ ] Create baseline tests before changing behaviour.
- [ ] Establish a changelog and experiment-record format.

### Phase 1 — C++ core runtime
- [ ] Implement a minimal C++ runtime and component interfaces.
- [ ] Add input validation, logging, deterministic processing, and error handling.
- [ ] Build and run unit tests with a free compiler such as GCC or Clang.
- [ ] Keep the first version CPU-only.

### Phase 2 — Persistent state
- [ ] Define a versioned state schema.
- [ ] Implement bounded update rules and reset behaviour.
- [ ] Implement save/load with corruption and invalid-input tests.
- [ ] Verify that state persists and changes only through documented operations.

### Phase 3 — Memory
- [ ] Implement event storage and retrieval.
- [ ] Separate observed data from inferred and generated data.
- [ ] Test retrieval, updates, persistence, expiry, and deletion.

### Phase 4 — Global workspace
- [ ] Implement deterministic candidate selection and broadcast.
- [ ] Log selection reasons and rejected candidates.
- [ ] Test conflicts, ties, missing inputs, and component failures.

### Phase 5 — Self-model
- [ ] Add a limited model of system capabilities, limits, active modules, and recent actions.
- [ ] Test whether its reports match runtime records.
- [ ] Ensure it can report uncertainty and unknown information.

### Phase 6 — Affective computational control
- [ ] Define measurable variables and update equations.
- [ ] Test bounds, stability, recovery, and interaction with task priorities.
- [ ] Compare against a simple non-affective baseline.
- [ ] Avoid presenting computational control variables as actual feelings.

### Phase 7 — Optional Verilog and quantum research
- [ ] Build small Verilog modules with self-checking testbenches.
- [ ] Run and record Icarus Verilog / Verilator results.
- [ ] Keep quantum experiments reproducible on local simulators.
- [ ] Compare both optional subsystems against classical software baselines.

### Phase 8 — Evaluation and ablation
- [ ] Define measurable research questions before experiments.
- [ ] Disable one subsystem at a time (state, memory, workspace, self-model, affective control).
- [ ] Compare task performance, stability, reproducibility, and resource use.
- [ ] Publish negative results and limitations as well as positive results.
- [ ] Do not treat successful tests as evidence of consciousness.

### Phase 9 — Optional interfaces and printable outputs
- [ ] Add a monitoring interface only after core APIs stabilise.
- [ ] Export diagrams and schematics where supported by the toolchain.
- [ ] Label all diagrams as conceptual, simulated, or synthesised as appropriate.

## 6. Verification and quality rules

A component is not marked complete merely because code was written or compiled.

For each component:
1. Record the compiler/tool and version.
2. Run syntax/build checks.
3. Run unit tests and relevant integration tests.
4. Include edge cases, invalid inputs, and reset/recovery tests.
5. Save the exact command and result summary.
6. Distinguish **not tested**, **build passed**, **simulation passed**, and **hardware tested**.
7. Never claim physical hardware verification when only software simulation was performed.

Every Verilog module must be simulated with Icarus Verilog before being treated as verified. C++ and Python components require their own relevant tests. Quantum experiments require reproducible circuit and backend records.

## 7. £0 and accessibility policy

- Prefer free, open-source tools and local CPU execution.
- Do not require a credit card, paid cloud account, or paid hardware to complete the core roadmap.
- Treat cloud free tiers as optional conveniences, not guaranteed infrastructure.
- Document resource requirements and provide lightweight test modes suitable for modest devices.
- Keep the first milestones small enough to build and verify incrementally.

## 8. Research questions and limits

NP1 may investigate questions such as:
- Does persistent internal state improve consistency across tasks?
- Does memory improve retrieval and continuity compared with a no-memory baseline?
- Does global-workspace arbitration improve coordination between modules?
- Does a self-model improve error reporting and capability awareness?
- Do affective computational control variables measurably change prioritisation or adaptation?
- Do optional quantum or neuromorphic experiments provide benefits over classical baselines?

These are testable engineering and research questions. Passing them does not establish subjective experience. Claims about consciousness require a separate, carefully justified scientific argument and must remain explicitly uncertain.

## 9. Project status

The architecture and roadmap above are plans, not completed features. Each checkbox should be marked only after implementation and recorded verification. The original plan is preserved separately in `NP1_plan_backup_20270102.md`.

## 10. License

MIT License. See the repository's `LICENSE` file for the full terms.
