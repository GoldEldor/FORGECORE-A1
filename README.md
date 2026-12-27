# FORGECORE-A1

**An experimental open-source AI accelerator architecture built with Verilog.**

FORGECORE-A1 is a hardware engineering project exploring how a dedicated Tensor Processing Unit (TPU) could accelerate artificial intelligence workloads.

The project focuses on designing and testing digital hardware components, starting with basic arithmetic circuits and progressing towards more advanced AI-processing architecture.

## 🎯 Project Goals

- Explore custom hardware for AI acceleration.
- Design arithmetic units using Verilog.
- Develop Multiply-Accumulate (MAC) processing.
- Explore 2×2 processing-grid and future systolic-array architectures.
- Test and improve designs through simulation.
- Make the project freely accessible to everyone.

## 🧩 Planned Architecture

The development roadmap includes:

1. Full Adder
2. 4-bit Adder
3. Multiplier
4. Multiply-Accumulate (MAC) Unit
5. 2×2 Processing Grid (current integration); sustained streaming systolic array remains future work
6. Verification and simulation

These are development goals, not claims that every component is already implemented.

## 🛠️ Technology

- Verilog — digital hardware description.
- GitHub — source-code management.
- Hardware simulation tools — testing designs before physical implementation.

## 📍 Development Status

FORGECORE-A1 is an experimental project under development.

The current integrated design contains four arithmetic processing elements arranged as a 2×2 processing grid, with separate compute-control and memory-control interfaces. It is an experimental simulation design, not a physical chip.

A sustained streaming systolic array, automatic compute-to-memory transfer, and physical hardware implementation remain future development work. See `VERIFICATION_RESULTS.md` for stage-by-stage results and known archive limitations.

## 🌍 Open Development

The project aims to be accessible to people regardless of their financial situation.

Contributions, suggestions, testing, and educational use are welcome.

## 📖 Usage

This project can be recreated by anyone and improved.

## 📜 License

The project is licensed under the MIT License. See the repository's `LICENSE` file for the licensing terms.
