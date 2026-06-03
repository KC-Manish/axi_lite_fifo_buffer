# Specification: AXI-Lite Controlled FIFO Buffer Memory IP

## 1. Overview

This IP contains an AXI-Lite slave register interface, a FIFO, internal buffer memory, and a control FSM.

The IP supports two main data movement modes:

- FIFO to Buffer Memory
- Buffer Memory to FIFO

## 2. Parameters

| Parameter | Default | Description |
|----------|---------|-------------|
| ADDR_WIDTH | 32 | AXI-Lite address width |
| DATA_WIDTH | 32 | AXI-Lite data width |
| FIFO_DEPTH | 16 | FIFO depth in words |
| MEM_DEPTH | 256 | Buffer memory depth in words |

## 3. AXI-Lite Interface

Supported AXI-Lite channels:

- AW: write address
- W: write data
- B: write response
- AR: read address
- R: read data response

Burst is not supported because this is AXI-Lite.

## 4. Register Behavior

### CONTROL

- `START`: writing 1 starts transfer.
- `MODE`: 0 = FIFO to memory, 1 = memory to FIFO.
- `FIFO_RESET`: writing 1 clears FIFO.
- `IRQ_EN`: enables interrupt output.

### STATUS

Read-only status.

### FIFO_WDATA

Writing to this address pushes data into FIFO.
If FIFO is full, overflow is set.

### FIFO_RDATA

Reading from this address pops data from FIFO.
If FIFO is empty, underflow is set and read data returns 0.

### IRQ_STATUS

Write-one-to-clear interrupt status bits.

## 5. FSM Behavior

### IDLE

Wait for CONTROL.START.

### FIFO_TO_MEM

Pop FIFO data and write into buffer memory.

### MEM_TO_FIFO

Read buffer memory and push into FIFO.

### DONE

Set done status and interrupt if enabled.

## 6. Error Conditions

| Error | Condition |
|-------|-----------|
| Overflow | CPU/FSM tries to push FIFO when full |
| Underflow | CPU/FSM tries to pop FIFO when empty |
| Invalid Length | Transfer length is 0 |
