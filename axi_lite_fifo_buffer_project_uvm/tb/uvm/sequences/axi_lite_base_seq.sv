class axi_lite_base_seq extends uvm_sequence #(axi_lite_item);

  `uvm_object_utils(axi_lite_base_seq)

  localparam bit [31:0] REG_CONTROL    = 32'h00;
  localparam bit [31:0] REG_STATUS     = 32'h04;
  localparam bit [31:0] REG_FIFO_WDATA = 32'h08;
  localparam bit [31:0] REG_FIFO_RDATA = 32'h0C;
  localparam bit [31:0] REG_FIFO_LEVEL = 32'h10;
  localparam bit [31:0] REG_BUF_ADDR   = 32'h14;
  localparam bit [31:0] REG_BUF_LENGTH = 32'h18;
  localparam bit [31:0] REG_IRQ_STATUS = 32'h1C;

  function new(string name = "axi_lite_base_seq");
    super.new(name);
  endfunction

  task axi_write(bit [31:0] addr, bit [31:0] data);
    axi_lite_item item;
    item = axi_lite_item::type_id::create("wr_item");
    item.cmd  = axi_lite_item::AXI_WRITE;
    item.addr = addr;
    item.data = data;
    item.strb = 4'hF;
    start_item(item);
    finish_item(item);
  endtask

  task axi_read(bit [31:0] addr, output bit [31:0] data);
    axi_lite_item item;
    item = axi_lite_item::type_id::create("rd_item");
    item.cmd  = axi_lite_item::AXI_READ;
    item.addr = addr;
    start_item(item);
    finish_item(item);
    data = item.rdata;
  endtask

endclass
