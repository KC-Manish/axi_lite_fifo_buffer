# Verification Plan

## 1. Testbench Architecture

```text
tb_top
 |
 +-- DUT
 |
 +-- axi_lite_if
 |
 +-- uvm_test
      |
      +-- env
           |
           +-- axi_lite_agent
           |    |
           |    +-- sequencer
           |    +-- driver
           |    +-- monitor
           |
           +-- scoreboard
           +-- coverage
           +-- RAL model
```

## 2. Tests

| Test | Description |
|------|-------------|
| axi_fifo_smoke_test | Basic register writes and FIFO to memory start |
| reg_reset_test | Check reset values |
| reg_rw_test | Check RW/RO/WO behavior |
| fifo_write_read_test | Push/pop FIFO through AXI-Lite |
| fifo_overflow_test | Push more than FIFO depth |
| fifo_underflow_test | Read empty FIFO |
| fifo_to_mem_test | Move FIFO contents to memory |
| mem_to_fifo_test | Move memory contents to FIFO |
| irq_test | Check IRQ generation and clear |
| back_to_back_test | Multiple transfers |

## 3. Scoreboard

The scoreboard should maintain a reference model:

- FIFO queue model
- Buffer memory associative array/model
- Register shadow model

Checks:

- FIFO_LEVEL matches queue size
- Read data matches expected queue front
- Done bit set after expected transfer length
- Overflow/underflow set correctly

## 4. Functional Coverage

Covergroups:

- Register address access
- Read/write operation type
- CONTROL mode
- FIFO level ranges
- Transfer length ranges
- Error scenarios
- IRQ generation and clear

## 5. Assertions

Recommended SVA:

- AXI VALID stable until READY
- BVALID only after AW and W accepted
- RVALID only after AR accepted
- No FIFO push when full
- No FIFO pop when empty
