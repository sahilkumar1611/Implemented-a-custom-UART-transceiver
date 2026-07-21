# UART (Universal Asynchronous Receiver-Transmitter) in Verilog

## Project Overview
This project implements a complete Universal Asynchronous Receiver-Transmitter (UART) system in Verilog. UART is a standard communication protocol utilized for asynchronous serial communication between devices. 

The repository includes both the Transmitter (TX) and Receiver (RX) modules, each governed by Finite State Machines (FSM), as well as a comprehensive suite of testbenches to verify individual module functionality and overall system integration. The communication operates under the standard 8-N-1 configuration (8 data bits, no parity, 1 stop bit).

## System Architecture
The architecture comprises three primary components: the Transmitter, the Receiver, and the Top-Level Integration (Connect Test).

### 1. Baud Rate Generation
Both modules employ an internal baud rate generator derived from a 50 MHz system clock. 
* Transmitter Tick: Asserts every 2604 clock cycles (50,000,000 / 2604 approximately 19,200 baud).
* Receiver Tick: Asserts at 1302 clock cycles (half-bit duration) upon detecting the start bit, ensuring the data line is sampled exactly in the middle of the bit period to maximize stability and noise immunity.

### 2. UART Transmitter (uart_tx)
The transmitter is responsible for serializing 8-bit parallel data. It operates utilizing a 4-state Moore/Mealy FSM:
* Idle: The TX line is held HIGH. The system waits for the `tx_start` signal.
* Start: Pulls the TX line LOW for one bit period to signal the initiation of a transmission. Loads the data into the shift register.
* Trans (Transmit): Shifts the 8-bit data out onto the TX line, LSB (Least Significant Bit) first. Employs a bit counter to track progress.
* Stop: Drives the TX line HIGH for one bit period to indicate the end of the frame, asserting the `tx_done` flag.

### 3. UART Receiver (uart_rx)
The receiver converts incoming serial data back into an 8-bit parallel format using a synchronized FSM:
* Idle: Monitors the RX line for a HIGH-to-LOW transition (Start bit).
* Start: Waits for a half-bit duration to verify the start bit remains LOW, thereby rejecting transient noise spikes. If valid, it resets the bit counter.
* Trans (Receive): Samples the data line in the middle of each subsequent bit period, shifting the acquired data into a buffer.
* Stop: Samples the stop bit and asserts the `rx_done` flag for precisely one clock cycle, signaling that the reconstructed 8-bit output (`data_out`) is available.

### 4. Integration & Connect Test (uart_tb)
The top-level connect test (`connect_test.v` containing `uart_tb`) interconnects the `uart_tx` and `uart_rx` modules via a single virtual wire (`serial_wire`). It simulates the full data link layer by directing the transmitter to send a byte and monitoring the receiver to ensure accurate byte reconstruction.

## Key Features
* Robust FSM Design: Clean implementation of Finite State Machines for predictable routing and data handling.
* Mid-Bit Sampling: The receiver utilizes an offset timer (1302 cycles) to sample data precisely in the middle of the signal phase.
* Glitch Rejection: The receiver verifies the start bit before transitioning to the receiving state, preventing false starts triggered by noise.
* Parameterized-Ready Timing: While configured for 19200 baud on a 50MHz clock, the timing variables (2604 and 1302) serve as easily adjustable divisors for varying clock speeds or baud rates.
* Comprehensive Verification: Includes standalone testbenches for TX and RX, alongside an integrated loopback-style interconnect testbench.

## How to Run the Project

### Primary Method: Xilinx Vivado
As this project was developed and verified using Xilinx Vivado, it is the recommended environment for simulation and waveform analysis.

1. Launch Xilinx Vivado and create a new RTL Project.
2. Add the design source files: `transmiter.v` and `receiver.v`.
3. Add the simulation source files: `tx_tb.v`, `rx_tb.v`, and the top-level testbench `connect_test.v` (module `uart_tb`).
4. In the Sources panel, set `uart_tb` (or your preferred individual testbench) as the Top Module for simulation.
5. Navigate to Flow Navigator -> Simulation and click **Run Simulation** -> **Run Behavioral Simulation**.
6. A simulation window will open. You can view the timing diagrams and verify the transmission and reception of data (e.g., bytes `0xA5` and `0x5A`) directly in the Vivado waveform viewer.

### Alternative Method: Icarus Verilog & GTKWave
If you prefer using lightweight open-source tools, you can compile and simulate via the command line.

1. Ensure Icarus Verilog (`iverilog`) and GTKWave are installed on your system.
2. Compile the top-level system:
   ```bash
   iverilog -o uart_sim connect_test.v transmiter.v receiver.v
   ```
3. Execute the simulation:
   ```bash
   vvp uart_sim
   ```
4. View the generated waveform files (`transmit.vcd`, `receiver.vcd`) using GTKWave:
   ```bash
   gtkwave receiver.vcd
   ```

## Learnings & Professional Development
Developing this UART module provided substantial hands-on experience applicable to core electronics and digital design engineering:
1. Clock Domain and Timing Analysis: Calculating exact baud rate ticks and implementing half-bit sampling underscored the practical complexities of bridging fast system clocks with slower communication interfaces.
2. Advanced FSM Construction: Reinforced best practices in separating next-state logic, memory registers, and output logic to engineer reliable, glitch-free State Machines.
3. Asynchronous Handshaking Protocols: Deepened understanding of managing data pipelines when no shared clock exists between the sender and receiver.
4. Hardware Verification: Developing modular testbenches and a top-level integration environment demonstrated the critical industry practice of verifying sub-components prior to full system integration.
