# UART IP Core (Verilog HDL)

## 1. Project overview
A synthesizable UART transmitter and receiver for asynchronous serial communication. The reference implementation uses **8 data bits, no parity, one stop bit (8N1)** and sends the least-significant bit first.

A loopback top module connects TX directly to RX for simulation. In a real SoC, TX and RX connect to external pins or a serial interface.

## 2. Features
- UART TX and RX RTL modules.
- FSM-based transmitter and receiver.
- Two-flop synchronizer on the asynchronous RX input.
- Parameterized clocks-per-bit.
- One-clock `tx_done` and `rx_valid` status pulses.
- Receiver framing-error indication.
- Testbench checks four byte values: `55`, `A3`, `00`, and `FF`.

## 3. UART frame format
- Idle line: logic 1.
- Start bit: logic 0.
- Data: 8 bits, LSB first.
- Parity: none.
- Stop bit: logic 1.

## 4. Files
```text
rtl/uart_tx.v       UART transmitter
rtl/uart_rx.v       UART receiver
rtl/uart_top.v      TX-to-RX loopback top module
testbench/uart_tb.v Self-checking simulation testbench
docs/uart_block_diagram.png
results/             Simulation output and waveform (generated when simulated)
```

## 5. Parameters and timing
`CLKS_PER_BIT = clock_frequency / baud_rate`.

Example:
- Clock frequency: 50 MHz
- Baud rate: 9600
- `CLKS_PER_BIT = 50,000,000 / 9,600 = 5208` (integer approximation)

For the included testbench, `CLKS_PER_BIT=16` is deliberately used to keep simulation short. It is a simulation setting, not a standard baud-rate claim.

The nominal bit period is:
`Tbit = CLKS_PER_BIT × Tclk`

The nominal baud rate is:
`baud = Fclk / CLKS_PER_BIT`

Use a clock and baud-rate pair that gives an acceptable integer divisor. For production IP, consider a fractional baud-rate generator if the required divisor is not an adequate integer approximation.

## 6. Module interfaces

### uart_tx
Inputs: `clk`, active-low asynchronous reset `rst_n`, one-cycle `tx_start`, byte `tx_data[7:0]`.
Outputs: `tx_serial`, `tx_busy`, one-cycle `tx_done`.

Hold `tx_data` stable when asserting `tx_start`. Start a new transfer only when `tx_busy=0`.

### uart_rx
Inputs: `clk`, `rst_n`, asynchronous serial input `rx_serial`.
Outputs: received `rx_data[7:0]`, one-cycle `rx_valid`, one-cycle `framing_error`.

### uart_top
Connects the transmitter output to receiver input for loopback verification.

## 7. FSM operation
TX states: `IDLE → START → DATA → STOP → IDLE`.
RX states: `IDLE → START_BIT → DATA_BITS → STOP_BIT → IDLE`.

The receiver checks the start bit near its midpoint, then samples data bits one bit period apart.

## 8. Setup
Install:
- Icarus Verilog (`iverilog` and `vvp`)
- GTKWave

Alternatively use EDA Playground with a Verilog simulator.

## 9. Run simulation (Icarus Verilog)
Run these commands from the project root:

```bash
iverilog -g2012 -o results/uart_sim rtl/uart_tx.v rtl/uart_rx.v rtl/uart_top.v testbench/uart_tb.v
vvp results/uart_sim
gtkwave results/uart_waveform.vcd
```

Expected console output includes:
```text
RX byte = 0x55
RX byte = 0xa3
RX byte = 0x00
RX byte = 0xff
TEST PASSED: all UART loopback tests completed.
```

If the VCD path cannot be created, create the `results` directory first. It is included in this project.

## 10. Example simulation results and waveform

The `results/` folder includes an **illustrative expected-output log** and an
**ideal 8N1 serial-line waveform reference** for bytes `55`, `A3`, `00`, and
`FF`. These files are examples generated from the protocol timing definition;
they are **not captured results from running Icarus Verilog**.

Run the commands in Section 9 to generate the actual simulator VCD and console
output. Use GTKWave to inspect the real waveform, then save your own screenshot
and actual run log before submitting the project as verified.

## 11. Timing analysis
For the testbench:
- `Tclk = 10 ns` (100 MHz)
- `CLKS_PER_BIT = 16`
- `Tbit = 16 × 10 ns = 160 ns`
- `Baud = 100 MHz / 16 = 6.25 Mbaud` (simulation-only setting)

For a 50 MHz clock and 9600 baud:
- `Tclk = 20 ns`
- `CLKS_PER_BIT = 5208`
- `Tbit ≈ 104.16 µs`
- Actual baud ≈ 50,000,000 / 5208 ≈ 9600.61 baud

## 12. Verification checklist
- [ ] Reset places TX output at idle-high.
- [ ] TX sends start bit, 8 data bits LSB-first, and stop bit.
- [ ] RX detects start bit and samples 8 data bits.
- [ ] `rx_valid` pulses for a correctly received byte.
- [ ] Framing error is asserted for a low stop bit.
- [ ] Test different bytes and baud-rate divisors.
- [ ] Inspect TX/RX waveforms in GTKWave.

## 13. Known limitations / next improvements
This is an educational reference IP, not a production-certified UART. It does not include parity, configurable word length, FIFOs, flow control, programmable registers, bus interface (APB/AXI), oversampling majority vote, or formal verification. The RX synchronizer reduces metastability risk but does not eliminate it. For production use, add CDC review, robust oversampling, reset-domain review, lint, synthesis, and timing constraints.

## 14. Submission
Publish the complete project in a **public GitHub repository**. Include the RTL, testbench, block diagram, waveform screenshot, simulation log, and this README. Add your actual repository URL to your internship portal submission.
