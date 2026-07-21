# MIPS 32-Bit 5-Stage Pipelined Processor

## Project Overview
This project is a hardware implementation of a 32-bit MIPS processor featuring a 5-stage pipeline. Written in Verilog, it demonstrates fundamental concepts of computer architecture, instruction-level parallelism, and hazard management.

## System Architecture
The processor is designed with a classic 5-stage pipeline, utilizing a two-phase clocking mechanism (`clk1` and `clk2`) to separate stage triggers and avoid race conditions:

1. **Instruction Fetch (IF):** Fetches the next instruction from memory using the Program Counter (PC). It handles branch target updates and is triggered by the positive edge of `clk1`.
2. **Instruction Decode (ID):** Decodes the opcode, fetches operands from the general-purpose registers, and sign-extends 16-bit immediate values to 32 bits. Triggered by the negative edge of `clk2`.
3. **Execution (EX):** Performs ALU operations for Register-to-Register (RR), Register-to-Memory (RM), address calculation for Loads/Stores, and condition checking for Branches. Triggered by the positive edge of `clk1`.
4. **Memory (MEM):** Handles data memory access, writing to or reading from memory based on STORE or LOAD instructions respectively. Triggered by the positive edge of `clk2`.
5. **Write Back (WB):** Writes the computed ALU results or loaded memory data back into the destination register. Triggered by the positive edge of `clk1`.

### Memory & Storage
*   **Registers:** 32 general-purpose 32-bit registers (`REGISTER[0:31]`).
*   **Memory:** 1024 x 32-bit data/instruction memory (`MEM[0:1023]`).

## Modules
*   **`pipe_MIPS32`**: The main processor core encompassing all pipeline stages, memory arrays, and control logic.
*   **`test_mips`**: The testbench module that initializes the processor, generates the two-phase clock, pre-loads the memory with a test program, and monitors output.

## Key Features
*   **Instruction Set:** Supports standard arithmetic/logical (ADD, SUB, AND, OR, SLT, MUL), immediate (ADDI, SUBI, SLTI), memory (LW, SW), and control flow (BEQZ, BNEQZ, HLT) instructions.
*   **Hazard Mitigation:** The testbench demonstrates data hazard management by inserting dummy instructions (NOP equivalents) between dependent operations.
*   **Branch Handling:** Supports dynamic PC updating and control flow redirection when branch conditions are met.
*   **Two-Phase Clocking:** Ensures stable data propagation across pipeline registers (`IF_ID`, `ID_EX`, `EX_MEM`, `MEM_WB`).

## How to Run the Project

### Primary Method: Xilinx Vivado
To simulate and view the waveforms using Xilinx Vivado:
1. Open Xilinx Vivado and create a new RTL project.
2. Add `pipe_MIPS32.v` as a design source and `test_mips.v` as a simulation source.
3. In the Flow Navigator, click on **Run Simulation** and select **Run Behavioral Simulation**.
4. Once the simulator opens, you can observe the register updates in the Tcl Console and view the pipeline stage transitions and data flow in the waveform viewer window.

### Alternative Method: Icarus Verilog and GTKWave
If you prefer using open-source command-line tools, you can use Icarus Verilog and GTKWave.

1.  **Compile the code:**
    ```bash
    iverilog -o mips_sim pipe_MIPS32.v test_mips.v
    ```
2.  **Run the simulation:**
    ```bash
    vvp mips_sim
    ```
    *(The simulation will output the final register states to your terminal)*.
3.  **View the Waveforms:**
    The testbench automatically generates a `mips.vcd` file upon completion. Open it using GTKWave:
    ```bash
    gtkwave mips.vcd
    ```

## Learnings
*   **Pipeline Synchronization:** Gained practical experience in isolating pipeline stages using distinct clock edges and phases to prevent data corruption across inter-stage registers.
*   **Hazard Management:** Encountered and mitigated data hazards. Realized that dependent instructions closely following each other require stalling or dummy instructions (NOPs) to ensure the correct values are read from the register bank before they are updated.
*   **Datapath Design:** Deepened understanding of how instructions flow through a CPU, from raw memory fetching to decoding opcodes and routing signals through multiplexers (simulated via `case` statements).
*   **Verilog Fundamentals:** Improved skills in behavioral modeling, utilizing non-blocking assignments (`<=`) with simulated propagation delays (`#2`) to accurately model hardware timings.
