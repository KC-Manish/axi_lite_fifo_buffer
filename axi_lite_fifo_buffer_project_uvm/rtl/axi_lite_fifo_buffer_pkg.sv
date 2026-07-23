package axi_lite_fifo_buffer_pkg;

  parameter int ADDR_WIDTH = 32;
  parameter int DATA_WIDTH = 32;
  parameter int FIFO_DEPTH = 16;
  parameter int MEM_DEPTH  = 256;

  localparam int STRB_WIDTH = DATA_WIDTH/8;

  localparam logic [7:0] REG_CONTROL    = 8'h00;
  localparam logic [7:0] REG_STATUS     = 8'h04;
  localparam logic [7:0] REG_FIFO_WDATA = 8'h08;
  localparam logic [7:0] REG_FIFO_RDATA = 8'h0C;
  localparam logic [7:0] REG_FIFO_LEVEL = 8'h10;
  localparam logic [7:0] REG_BUF_ADDR   = 8'h14;
  localparam logic [7:0] REG_BUF_LENGTH = 8'h18;
  localparam logic [7:0] REG_IRQ_STATUS = 8'h1C;

endpackage
