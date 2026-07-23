class axi_fifo_smoke_seq extends axi_lite_base_seq;

  `uvm_object_utils(axi_fifo_smoke_seq)

  function new(string name = "axi_fifo_smoke_seq");
    super.new(name);
  endfunction

  task body();
    bit [31:0] rdata;

    `uvm_info("SEQ", "Starting AXI FIFO smoke sequence", UVM_LOW)

    // Set buffer address and length
    axi_write(REG_BUF_ADDR,   32'h0000_0000);
    axi_write(REG_BUF_LENGTH, 32'd4);

    // Push 4 words into FIFO
    axi_write(REG_FIFO_WDATA, 32'h1111_0001);
    axi_write(REG_FIFO_WDATA, 32'h2222_0002);
    axi_write(REG_FIFO_WDATA, 32'h3333_0003);
    axi_write(REG_FIFO_WDATA, 32'h4444_0004);

    // Start FIFO to memory mode
    // CONTROL[0]=START, CONTROL[1]=MODE=0, CONTROL[3]=IRQ_EN
    axi_write(REG_CONTROL, 32'h0000_0009);

    repeat (20) begin
      axi_read(REG_STATUS, rdata);
      if (rdata[1]) break;
    end

    `uvm_info("SEQ", $sformatf("STATUS=0x%08x", rdata), UVM_LOW)

    // Clear IRQ done
    axi_write(REG_IRQ_STATUS, 32'h1);

    `uvm_info("SEQ", "Finished AXI FIFO smoke sequence", UVM_LOW)
  endtask

endclass
