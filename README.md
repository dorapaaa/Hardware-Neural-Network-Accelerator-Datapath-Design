# Hardware Neural Network Accelerator (AI Accelerator) in Verilog

A modular **3-Neuron Hardware Neural Network Inference Accelerator** and digital arithmetic building blocks designed and verified in **Verilog HDL** (IEEE 1364).

---

## Architecture Overview

The accelerator (`nn.v`) executes a multi-stage inference pipeline on two 32-bit signed inputs (`input_1`, `input_2`) using pre-trained weights and biases loaded from a dual-port parameter ROM (`WEIGHT_BIAS_MEMORY`) into a quad-read/dual-write Register File (`regfile`).

### RTL Modules (`rtl/`)
* **`nn.v`**: Top-level AI accelerator integrating a **7-state Moore FSM** (`DEACT`, `LOAD`, `PRE`, `INPUT`, `OUTPUT`, `POST`, `IDLE`), dual 32-bit ALUs, dual MAC units, a multi-port Register File, and overflow protection (saturating output to `0xFFFFFFFF` / `-1` and aborting to `IDLE` on arithmetic overflow).
* **`mac_unit.v`**: Combinational **Multiply-Accumulate (MAC)** neuron datapath computing `total_result = (op1 * op2) + op3` with independent multiplier and adder overflow/zero flags.
* **`alu.v`**: 32-bit signed **Arithmetic Logic Unit** supporting 12 operations (`ADD`, `SUB`, `MULT`, `AND`, `OR`, `NOR`, `NAND`, `XOR`, `SRL`, `SLL`, `SRA`, `SLA`), 64-bit intermediate multiplication product, and two's-complement overflow detection (`ovf`).
* **`regfile.v`**: Parameterized $16 \times 32$-bit **Multi-Port Register File** with asynchronous active-low reset (`resetn`), synchronous dual-port write (`writeReg1/2`), and combinational quad-port read (`readReg1..4`).
* **`calc.v` & `calc_enc.v`**: 16-bit accumulator-based FPGA calculator (`calc.v`) controlled via a structural **gate-level opcode encoder** (`calc_enc.v`) built from primitive logic gates (`not`, `and`, `or`, `xor`).

---

## Verification (`verif/`)

* **`tb_nn.v`**: Self-checking testbench comparing the hardware accelerator against a behavioral reference model (`nn_model`) across **300 randomized inference vectors** spanning mid-range signed values (`[-4096, 4095]`) and extreme positive/negative overflow stress ranges.
* **`calc_tb.v`**: Directed waveform testbench verifying reset behavior and sequential accumulator operations (`ADD`, `XOR`, `SRL`, `NOR`, `MULT`, `SLL`, `NAND`, `SUB`).

---

## Tools & Documentation
* **HDL & Simulation**: Verilog HDL, Icarus Verilog 12.0, EPWave / GTKWave
* **Full Technical Report**: Available in Greek (including FSM state diagrams, simulation waveforms, and timing analysis) at `docs/` (`hw_1_report.pdf`).
