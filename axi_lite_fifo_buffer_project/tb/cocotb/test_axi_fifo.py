import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

REG_CONTROL    = 0x00
REG_STATUS     = 0x04
REG_FIFO_WDATA = 0x08
REG_FIFO_RDATA = 0x0C
REG_FIFO_LEVEL = 0x10
REG_BUF_ADDR   = 0x14
REG_BUF_LENGTH = 0x18
REG_IRQ_STATUS = 0x1C


async def reset_dut(dut):
    dut.ARESETn.value = 0

    dut.S_AXI_AWADDR.value  = 0
    dut.S_AXI_AWVALID.value = 0
    dut.S_AXI_WDATA.value   = 0
    dut.S_AXI_WSTRB.value   = 0
    dut.S_AXI_WVALID.value  = 0
    dut.S_AXI_BREADY.value  = 0
    dut.S_AXI_ARADDR.value  = 0
    dut.S_AXI_ARVALID.value = 0
    dut.S_AXI_RREADY.value  = 0

    for _ in range(5):
        await RisingEdge(dut.ACLK)

    dut.ARESETn.value = 1

    for _ in range(2):
        await RisingEdge(dut.ACLK)


async def axi_write(dut, addr, data, strb=0xF):
    """Simple AXI-Lite write. AW and W are driven together."""
    await RisingEdge(dut.ACLK)

    dut.S_AXI_AWADDR.value  = addr
    dut.S_AXI_AWVALID.value = 1
    dut.S_AXI_WDATA.value   = data
    dut.S_AXI_WSTRB.value   = strb
    dut.S_AXI_WVALID.value  = 1
    dut.S_AXI_BREADY.value  = 1

    aw_done = False
    w_done = False

    while not (aw_done and w_done):
        await RisingEdge(dut.ACLK)
        if int(dut.S_AXI_AWREADY.value):
            aw_done = True
            dut.S_AXI_AWVALID.value = 0
        if int(dut.S_AXI_WREADY.value):
            w_done = True
            dut.S_AXI_WVALID.value = 0

    while not int(dut.S_AXI_BVALID.value):
        await RisingEdge(dut.ACLK)

    assert int(dut.S_AXI_BRESP.value) == 0, "AXI write response was not OKAY"

    await RisingEdge(dut.ACLK)
    dut.S_AXI_BREADY.value = 0


async def axi_read(dut, addr):
    """Simple AXI-Lite read."""
    await RisingEdge(dut.ACLK)

    dut.S_AXI_ARADDR.value  = addr
    dut.S_AXI_ARVALID.value = 1
    dut.S_AXI_RREADY.value  = 1

    while not int(dut.S_AXI_ARREADY.value):
        await RisingEdge(dut.ACLK)

    await RisingEdge(dut.ACLK)
    dut.S_AXI_ARVALID.value = 0

    while not int(dut.S_AXI_RVALID.value):
        await RisingEdge(dut.ACLK)

    data = int(dut.S_AXI_RDATA.value)
    resp = int(dut.S_AXI_RRESP.value)
    assert resp == 0, "AXI read response was not OKAY"

    await RisingEdge(dut.ACLK)
    dut.S_AXI_RREADY.value = 0

    return data


@cocotb.test()
async def fifo_basic_write_read_test(dut):
    """Push data through FIFO_WDATA and read it back from FIFO_RDATA."""
    cocotb.start_soon(Clock(dut.ACLK, 10, units="ns").start())
    await reset_dut(dut)

    await axi_write(dut, REG_FIFO_WDATA, 0x11110001)
    await axi_write(dut, REG_FIFO_WDATA, 0x22220002)

    level = await axi_read(dut, REG_FIFO_LEVEL)
    assert level == 2, f"Expected FIFO level 2, got {level}"

    data0 = await axi_read(dut, REG_FIFO_RDATA)
    data1 = await axi_read(dut, REG_FIFO_RDATA)

    assert data0 == 0x11110001, f"Expected first FIFO data 0x11110001, got 0x{data0:08x}"
    assert data1 == 0x22220002, f"Expected second FIFO data 0x22220002, got 0x{data1:08x}"


@cocotb.test()
async def fifo_to_memory_start_test(dut):
    """Program buffer address/length, push FIFO data, and start FIFO-to-memory mode."""
    cocotb.start_soon(Clock(dut.ACLK, 10, units="ns").start())
    await reset_dut(dut)

    await axi_write(dut, REG_BUF_ADDR, 0)
    await axi_write(dut, REG_BUF_LENGTH, 4)

    await axi_write(dut, REG_FIFO_WDATA, 0xAAAA0001)
    await axi_write(dut, REG_FIFO_WDATA, 0xBBBB0002)
    await axi_write(dut, REG_FIFO_WDATA, 0xCCCC0003)
    await axi_write(dut, REG_FIFO_WDATA, 0xDDDD0004)

    # CONTROL[0] START=1, CONTROL[1] MODE=0 FIFO->MEM, CONTROL[3] IRQ_EN=1
    await axi_write(dut, REG_CONTROL, 0x00000009)

    status = 0
    for _ in range(30):
        status = await axi_read(dut, REG_STATUS)
        if status & 0x2:  # DONE bit
            break

    assert status & 0x2, f"DONE bit was not set. STATUS=0x{status:08x}"
    assert int(dut.irq.value) == 1, "IRQ should be asserted after done"

    await axi_write(dut, REG_IRQ_STATUS, 0x1)
