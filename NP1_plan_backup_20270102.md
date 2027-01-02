# Backup of NP1_plan.md

This is an unchanged backup of the original NP1_plan.md from the main branch, captured before the merged-plan update on 2027-01-02.

# NP1 (New Chip 1)

**Status:** Not yet built  
**Budget:** Strict £0  
**Chances of success:** 90%

**NP1 (New Chip 1)** is an experimental, **non-physical hardware architecture** built on a **strict £0 budget**, exploring whether **synthetic emotional states** can emerge from hybrid computing designs—combining **quantum indeterminacy (QPU)**, **neuromorphic spiking circuits (Verilog)**, **real-time system reflexes (C/C++)**, and **high-level cognitive expression (Python + NPU/LPU)**.

> **Built for Everyone (£0 Cost):** NP1 is **non-physical hardware**—real, compiled chip architecture built entirely with free, open-source compilers and free-tier cloud/local backends. **Anyone can build, run, and experiment with it on a strict £0 budget regardless of their finances**, with zero paid software or expensive lab equipment required. **You can also print it**—exporting full RTL schematic diagrams to paper or 3D-printing a physical chip model and enclosure to bring the architecture onto your desk. Everything is strictly tested and verified on a compiler.

---

## 🧠 Core Concept

Instead of hardcoding `if/else` mood trees in software, **NP1** models emotions as **competing hardware-level system biases** across four specialized compute layers:

1. **Quantum Core (QPU / Python + Qiskit):** Models emotional ambiguity using superposition and entangled mood axes (e.g., *Curiosity* vs. *Caution*), collapsing into a concrete affective bias upon sensory measurement via free-tier cloud QPUs or local quantum backends.
2. **Neuromorphic Reflexes (Verilog RTL):** Implements Leaky Integrate-and-Fire (LIF) spiking neurons in true hardware description language, governed by global neuromodulator registers (`cortisol`, `dopamine`, `energy`) that shift firing thresholds on every compiled clock cycle.
3. **Sensory & Homeostatic Bridge (C & C++):** Runs compiled native binaries to read system and environmental inputs (CPU temperature, input frequency, power draw) and translate stressors into hardware register updates and quantum circuit rotation angles.
4. **Cognitive & Expressive Layer (NPU / LPU + Python):** Streams live internal state vectors into neural engines or ultra-low-latency LPUs to modulate decision-making and natural language tone.

---

## 🏗️ System Architecture

```text
[ System Telemetry / User Input ]
               │
               ▼
┌──────────────────────────────┐
│   Sensory & Reflex Bridge    │  ◄── C / C++ (Compiled Native Code)
└──────────────┬───────────────┘
               │
       ┌───────┴───────┐
       ▼               ▼
┌─────────────┐ ┌──────────────┐
│ Quantum Core│ │ Neuromorphic │  ◄── QPU (Qiskit) + Compiled Verilog RTL
│   (QPU)     │ │ Core (HDL)   │      Superposition & Hardware Hormones
└──────┬──────┘ └──────┬───────┘
       └───────┬───────┘
               ▼
┌──────────────────────────────┐
│   Cognitive & Voice Engine   │  ◄── Python + NPU / LPU
└──────────────────────────────┘
```

---

## 🛠️ Tech Stack & £0 Compiler Toolchain

Everything in NP1 uses **100% free, open-access compilers and tools** so anyone can build, run, or print it on a strict £0 budget:

* **Hardware Description & Printing:** Verilog compiled into native C++ models via **Verilator** or **Icarus Verilog**, with printable gate-level schematics (**Yosys / NetlistSVG**) and optional 3D-printable chip models (**STL / OpenSCAD**)
* **Systems & Reflexes:** C / C++ compiled natively with **GCC / Clang** (Low-latency input polling, memory-mapped register I/O, IPC bridge)
* **Quantum & AI Orchestration:** Python (`Qiskit` with free IBM Quantum access or `qiskit-aer`, `Lava-NC`, local open-weights models / free-tier LPU APIs)
* **Verification Workflow:** Every Verilog module, C/C++ binary, and quantum circuit is strictly tested and verified on a compiler.

---

## 📂 Repository Structure

```text
NP1/
├── hardware/
│   ├── rtl/                 # Verilog LIF neuron cores & neuromodulator bus
│   ├── tb/                  # Compiler testbenches
│   └── printable/           # Printable circuit schematics (SVG/PDF) & 3D models (STL)
├── firmware/
│   └── bridge/              # Compiled C/C++ hardware drivers & telemetry I/O
├── quantum/
│   └── affective_circuit.py # Qiskit QPU quantum circuits for mood collapse
├── cortex/
│   └── orchestrator.py      # Python telemetry & NPU/LPU interface
└── README.md
```

---

## 🚀 Roadmap

- [ ] **Phase 1 — Digital Homeostasis (Verilog):** Write and compile an 8-bit `stress` and `energy` register block with clock-driven decay and threshold modulation.
- [ ] **Phase 2 — Quantum Mood Collapse (QPU / Python):** Build and compile a 2-qubit entangled circuit mapping input disturbance to emotional state collapse.
- [ ] **Phase 3 — Hardware-Software Bridge (C/C++):** Compile native code linking the Verilog chip model, system telemetry, and QPU/NPU interfaces.
- [ ] **Phase 4 — Expressive Output & Printable Blueprints:** Stream live state vectors into language models and generate printable schematic/3D files for the chip.

---

## 📜 License

MIT License — This is open to anyone and can be improved.
