# AXI-Lite Controlled FIFO Buffer Memory IP

## Project Goal

This project is a portfolio-style RTL + UVM verification project.

The DUT is an AXI-Lite controlled FIFO buffer memory IP. A CPU/master accesses control/status registers through AXI-Lite. Data can be pushed into a FIFO and moved into internal buffer memory, or data can be loaded from buffer memory into FIFO and read back through AXI-Lite.

This project demonstrates:

- AXI-Lite slave RTL design
- Register bank design
- FIFO design
- Buffer memory design
- FSM/control logic
- Interrupt/status/error handling
- UVM testbench architecture
- AXI-Lite UVC
- RAL/register model
- Scoreboard
- Functional coverage
- Directed and random tests

## Top Architecture

```text
AXI-Lite Master / UVM Agent
        |
        v
+--------------------------+
| axi_lite_fifo_buffer_top |
|                          |
| +----------------------+ |
| | AXI-Lite Slave IF    | |
| +----------------------+ |
|            |             |
|            v             |
| +----------------------+ |
| | Register Bank        | |
| +----------------------+ |
|            |             |
|            v             |
| +----------------------+ |
| | Control FSM          | |
| +----------------------+ |
|      |             |      |
|      v             v      |
| +---------+   +----------+|
| | FIFO    |   | Buffer   ||
| |         |   | Memory   ||
| +---------+   +----------+|
+--------------------------+
```

## Main Modes

### Mode 1: FIFO to Buffer Memory

CPU writes data to FIFO using AXI-Lite `FIFO_WDATA`.
Then CPU sets `CONTROL.START=1` and `CONTROL.MODE=0`.

The FSM moves data:

```text
FIFO -> Buffer Memory
```

### Mode 2: Buffer Memory to FIFO

CPU preloads buffer memory through direct testbench memory access or future extension.
Then CPU sets `CONTROL.START=1` and `CONTROL.MODE=1`.

The FSM moves data:

```text
Buffer Memory -> FIFO
```

CPU reads data from FIFO through AXI-Lite `FIFO_RDATA`.

## Register Map

| Offset | Name       | Access | Description |
|-------:|------------|--------|-------------|
| 0x00 | CONTROL    | RW | start, mode, fifo_reset, irq_en |
| 0x04 | STATUS     | RO | busy, done, fifo_full, fifo_empty |
| 0x08 | FIFO_WDATA | WO | CPU write data into FIFO |
| 0x0C | FIFO_RDATA | RO | CPU read data from FIFO |
| 0x10 | FIFO_LEVEL | RO | FIFO fill count |
| 0x14 | BUF_ADDR   | RW | Start address in buffer memory |
| 0x18 | BUF_LENGTH | RW | Number of words to transfer |
| 0x1C | IRQ_STATUS | RW1C | done, overflow, underflow |

## CONTROL Register

| Bit | Name | Description |
|----:|------|-------------|
| 0 | START | Start transfer |
| 1 | MODE | 0: FIFO to memory, 1: memory to FIFO |
| 2 | FIFO_RESET | Reset FIFO |
| 3 | IRQ_EN | Enable interrupt |

## STATUS Register

| Bit | Name |
|----:|------|
| 0 | BUSY |
| 1 | DONE |
| 2 | FIFO_FULL |
| 3 | FIFO_EMPTY |
| 4 | OVERFLOW |
| 5 | UNDERFLOW |

## Verification Plan

### Directed Tests

1. Reset register test
2. AXI-Lite register read/write test
3. FIFO write/read test
4. FIFO overflow test
5. FIFO underflow test
6. FIFO to memory transfer test
7. Memory to FIFO transfer test
8. Interrupt done test
9. Invalid length test
10. Back-to-back transfer test

### Coverage

- Register access coverage
- CONTROL.MODE coverage
- FIFO full/empty coverage
- Overflow/underflow coverage
- Transfer length bins
- Buffer address bins
- Backpressure scenarios

## How to Compile

The provided Makefile is a starting point for Questa/ModelSim.

```bash
cd sim
make compile
make run TEST=axi_fifo_smoke_test
```

You may need to adjust UVM library path based on your environment.

## Open-Source Simulation Flow

The project now includes a Verilator + cocotb flow.

Install tools:

```bash
pip install cocotb
sudo apt install verilator gtkwave
```

Run simulation:

```bash
cd sim
make run
```

Open waveform:

```bash
make wave
```

Note: The SystemVerilog UVM files are kept for learning and future commercial-simulator practice. The open-source runnable flow uses cocotb instead of UVM because open-source UVM simulator support is still limited compared with Questa/Xcelium/VCS.
