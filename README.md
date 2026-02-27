# VHDL CPU Design - Datapath and Control

## Overview
This project implements a MIPS CPU in VHDL, constructed from modular components and integrated into a complete datapath and control system. The design follows synchronous digital design practices with a clear separation between datapath and control logic, and it is verified through simulation and prepared for FPGA deployment.

The CPU supports the full instruction lifecycle: fetch, decode, execute, memory access, and write-back. It is suitable for architecture demonstrations and FPGA prototyping.

## Key Features
- Modular VHDL architecture enabling component-level testing and reuse.
- 32-bit datapath with register file, ALU, and control unit.
- Branch, jump, and jump-register control flow.
- Simulation scripts for automated verification in ModelSim.
- FPGA deployment support for Nexys A7-100T.
- Clear separation between datapath and control logic.

## Architecture
Core components and responsibilities are summarized below.

### Core Components
| Component | Description |
| --- | --- |
| Program Counter | Synchronous PC update with reset support. |
| Next-Address Logic | Selects next PC value (PC+4, branch, jump, or jump register). |
| Instruction Cache | ROM-style storage for instruction fetch. |
| Sign Extension Unit | Extends 16-bit immediates to 32 bits with configurable modes for arithmetic, logical, and branch operations. |
| Register File | 32x32-bit registers with two read ports and one write port. |
| ALU | Performs arithmetic, logic, and comparison operations; generates `zero` and `overflow` flags. |
| Data Cache | 32x32-bit memory for load/store operations. |
| Control Unit | Decodes opcode and function fields to generate control signals. |

Integrated datapath implementation: `src/cpu_dp.vhd`.

## Datapath Documentation


### Full CPU Datapath
![alt text](docs/images/cpu-datapath.png)

This diagram shows the interaction between the program counter, instruction memory, control unit, register file, ALU, data memory, and next-address logic.

### Program Counter (PC)

**Function**
- Holds the address of the current instruction.
- Updates synchronously on the rising edge of `clk`.
- Resets to `0x00000000` when `reset` is asserted.

**Inputs**
- `pc_in[31:0]` — next address from next-address unit  
- `clk`, `reset`

**Output**
- `pc_out[31:0]` — address to instruction cache

The PC enables sequential execution and control-flow changes via the next-address unit.

### Next-Address Logic
![alt text](docs/images/Next-address-datapath.png)

**PC + 4 (sequential)**
- Default path increments the PC to the next word-aligned instruction (PC + 1 in the word-addressed model).

**Branch target calculation**
- Computes `PC + 1 + sign_ext(offset)` and selects it only when the branch condition is true (`beq`, `bne`, `bltz`); otherwise falls back to `PC + 1`.

**Jump target**
- For `j`, forms the jump address by zero-padding the 26-bit target on the left and loading it into the PC.

**Selection logic (mux control)**
- Final multiplexer selects among sequential/branch, jump target, or `jr` (PC <- `rs`) using `pc_sel`, while `branch_type` selects the active branch condition.

### Instruction Cache (I-CACHE)

**Function**
- Stores program instructions in a 32-word ROM.
- Outputs the instruction corresponding to the current PC address.

**Input**
- `address[4:0]` — lower bits of PC

**Output**
- `instruction[31:0]`

The instruction cache enables deterministic instruction fetch in the single-cycle design.

### Sign Extension Unit

**Function**
- Extends 16-bit immediates to 32 bits for ALU operations.
- Supports multiple extension modes via `func`.

**Inputs**
- `imm[15:0]` — immediate field from instruction  
- `func[1:0]` — extension mode control

**Output**
- `ext_imm[31:0]` — extended immediate

This unit enables I-type arithmetic, memory addressing, and branch offset calculations.

### Register File Datapath
![alt text](docs/images/regfile-datapath.png)

**Ports (Dual Read + Single Write)**
- Read port A: `read_a[4:0]` -> `out_a[31:0]` (asynchronous)
- Read port B: `read_b[4:0]` -> `out_b[31:0]` (asynchronous)
- Write port: `din[31:0]` written into `reg[write_address[4:0]]`

### ALU Datapath
![alt text](docs/images/alu-datapath.png)

**Inputs**
- `x`, `y`: 32-bit operands
- `add_sub`: selects addition (0) or subtraction (1)
- `logic_func[1:0]`: selects logical operation (AND, OR, XOR, NOR)
- `func[1:0]`: selects final output source (LUI, SLT, arithmetic, logic)

**Operation Selection**
- Arithmetic unit performs `x +/- y` based on `add_sub`.
- Logic unit performs bitwise operations based on `logic_func`.
- 4-to-1 multiplexer selection:
`00` -> `y` (LUI)  
`01` -> sign bit of (`x - y`) for SLT  
`10` -> arithmetic result  
`11` -> logic result

**Outputs**
- `output`: 32-bit selected result
- `zero`: asserted when arithmetic result equals zero
- `overflow`: asserted on signed overflow in two's complement arithmetic

**Status Flags**
- Zero flag enables branch decisions (e.g., BEQ).
- Overflow flag detects invalid signed arithmetic results.

**Control Signals**
- `write` (write-enable): when asserted, write occurs on the rising edge of `clk`
- `clk`: synchronous write timing (rising-edge triggered)
- `reset` (asynchronous): clears all 32 registers to zero when high

**Read/Write Behavior**
- Reads are combinational/asynchronous (outputs update immediately with address changes).
- Writes are synchronous (only update on `clk` rising edge when `write=1`).

### Data Cache (D-CACHE)
![alt text](docs/images/dcache-datapath.png)

**Function**
- Provides 32-word data memory for load/store instructions.
- Uses ALU output as the address.

**Inputs**
- `address[4:0]` — memory address from ALU  
- `d_in[31:0]` — data to write  
- `data_write` — write enable  
- `clk`, `reset`

**Output**
- `d_out[31:0]` — data read from memory

The data cache enables memory access for `lw` and `sw` instructions.

### Control Unit
Hardwired decode maps opcode and function fields to datapath control signals (register write, ALU operation, memory access, branch type, and PC selection), enabling single-cycle execution.

**Control Signal Mapping**
| Instruction | op | func | reg_write | reg_dst | reg_in_src | alu_src | add_sub | data_write | logic_func | func (ALU sel) | branch_type | pc_sel |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| lui | 001111 | X | 1 | 0 | 1 | 1 | 0 | 0 | 00 | 00 | 00 | 00 |
| add | 000000 | 100000 | 1 | 1 | 1 | 0 | 0 | 0 | 00 | 10 | 00 | 00 |
| sub | 000000 | 100010 | 1 | 1 | 1 | 0 | 1 | 0 | X | 10 | 00 | 00 |
| slt | 000000 | 101010 | 1 | 1 | 1 | 0 | 1 | 0 | X | 01 | 00 | 00 |
| addi | 001000 | X | 1 | 0 | 1 | 1 | 0 | 0 | 00 | 10 | 00 | 00 |
| slti | 001010 | X | 1 | 0 | 1 | 1 | 1 | 0 | X | 01 | 00 | 00 |
| and | 000000 | 100100 | 1 | 1 | 1 | 0 | X | 0 | 00 | 11 | 00 | 00 |
| or | 000000 | 100101 | 1 | 1 | 1 | 0 | X | 0 | 01 | 11 | 00 | 00 |
| xor | 000000 | 100110 | 1 | 1 | 1 | 0 | X | 0 | 10 | 11 | 00 | 00 |
| nor | 000000 | 100111 | 1 | 1 | 1 | 0 | X | 0 | 11 | 11 | 00 | 00 |
| andi | 001100 | X | 1 | 0 | 1 | 1 | X | 0 | 00 | 11 | 00 | 00 |
| ori | 001101 | X | 1 | 0 | 1 | 1 | X | 0 | 01 | 11 | 00 | 00 |
| xori | 001110 | X | 1 | 0 | 1 | 1 | X | 0 | 10 | 11 | 00 | 00 |
| lw | 100011 | X | 1 | 0 | 0 | 1 | 0 | 0 | X | 10 | 00 | 00 |
| sw | 101011 | X | 0 | X | X | 1 | 0 | 1 | X | 10 | 00 | 00 |
| j | 000010 | X | X | X | X | X | X | X | X | X | 00 | 01 |
| jr | 000000 | 001000 | X | X | X | X | X | X | X | X | 00 | 10 |
| bltz | 000001 | X | 0 | 0 | 0 | 0 | 0 | 0 | 00 | 00 | 11 | 00 |
| beq | 000100 | X | 0 | 0 | 0 | 0 | 0 | 0 | 00 | 00 | 01 | 00 |
| bne | 000101 | X | 0 | 0 | 0 | 0 | 0 | 0 | 00 | 00 | 10 | 00 |

**Legend**
- `X` = don't care
- `func (ALU sel)` selects LUI, SLT, arithmetic, or logic result
- `branch_type` selects branch condition
- `pc_sel` selects next PC source (sequential, jump, jr)

## Instruction Set

### R-Type
`add`, `sub`, `slt`, `and`, `or`, `xor`, `nor`, `jr`

### I-Type
`lui`, `addi`, `slti`, `andi`, `ori`, `xori`, `lw`, `sw`, `beq`, `bne`, `bltz`

### J-Type
`j`

## Simulation and Verification
Simulation is performed using the testbenches ModelSim `.do` scripts to verify individual components and full CPU integration. The scripts drive stimulus, capture internal signals, and validate expected behavior at each stage of the datapath.

**ALU**
![alt text](docs/images/alu-wave.png)
- Correct arithmetic and logic results.
- `zero` flag asserted on zero result.
- Signed overflow detection.

**Register File**
![alt text](docs/images/regfile-wave.png)
- Writes occur on clock edge.
- Reads reflect updated values.
- Proper reset initialization.

**Next-Address Logic**
![alt text](docs/images/nextaddress-wave.png)
- Correct PC increment.
- Accurate branch decision behavior.
- Jump and `jr` redirection.

**Full CPU**
![alt text](docs/images/cpu-wave.png)
- Correct instruction sequencing.
- Proper branch and jump execution.
- End-to-end datapath functionality.

## FPGA Implementation (Nexys A7-100T)
The project includes XDC constraint files for deployment on the Nexys A7-100T FPGA board. These map inputs to switches and buttons and outputs to LEDs for quick validation.

### Board Test Modules
| Module | File |
| --- | --- |
| ALU | `src/board/alu_board.vhd` |
| Register File | `src/board/regfile_board.vhd` |
| Next-Address | `src/board/next_address_board.vhd` |
| Full CPU | `src/cpu_dp.vhd` |

### I/O Mapping
- Switches and buttons provide control inputs.
- LEDs display outputs and status signals.


## Scalability and FPGA Resource Utilization

To evaluate scalability, the CPU was instantiated multiple times on the Nexys A7 (XC7A100T) FPGA using hierarchical designs (`five_cpu.vhd` and `ten_cpu.vhd`). Each instance runs independently and shares only clock and reset, demonstrating structural replication and synthesis behavior.

### Multi-CPU Designs
- 5-CPU system: `five_cpu.vhd` instantiates five independent CPU cores.
- 10-CPU system: `ten_cpu.vhd` instantiates two 5-CPU subsystems.
- `DONT_TOUCH` attributes prevent synthesis from collapsing identical instances into a single optimized core.

### Resource Utilization Summary
| Design | Slice Usage | LUTs | Registers | Slice % |
| --- | --- | --- | --- | --- |
| 1 CPU | 444 slices | 647 | 1221 | 2.8% |
| 5 CPUs | 3587 slices | 2855 | 5785 | 22.63% |
| 10 CPUs | 5667 slices | 5650 | 11570 | 35.75% |

### Observations
- Resource usage scales approximately linearly with the number of CPU instances.
- The 10-CPU design suggests ~3.6% slice usage per CPU.
- Theoretically, ~28 CPUs could fit before exhausting slice resources.
- Practical limits (routing congestion, timing closure, memory, tool runtime) will reduce this number.

### Toolchain and System Constraints
Increasing CPU instances significantly increases synthesis and implementation complexity:
- Larger netlists require more RAM and longer synthesis times.
- Timing closure becomes difficult due to routing congestion.
- Tool limitations and workstation memory can prevent successful implementation.
- Flat multi-CPU designs may fail before FPGA resources are fully utilized.

### Key Insight
This experiment demonstrates that FPGA resource availability is only one constraint; timing, routing, and tool scalability often become the limiting factors in large multi-core FPGA systems.

## How to Run

### Simulation (ModelSim)
Open ModelSim, compile the VHDL sources, and run the appropriate `.do` script for each component or the full CPU. The scripts are designed to exercise key behaviors and generate waveforms for inspection.

### FPGA Deployment (Vivado)
1. Open the Vivado project.
2. Set the top module (`cpu`).
3. Apply the appropriate `.xdc` constraints.
4. Generate the bitstream.
5. Program the Nexys A7 board.

## Technical Outcomes
This project demonstrates:
- CPU datapath design in VHDL.
- Control signal generation and instruction decoding.
- Branch and jump control flow implementation.
- Hardware verification through simulation.
- FPGA synthesis and deployment workflow.

## Future Work
- Pipeline implementation.
- Hazard detection and forwarding.
- Interrupt support.
- Memory-mapped I/O.
- Integration with an assembler toolchain.
