`timescale 1ns/1ps

module tb_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  logic clk;
  logic rst_n;
  logic irq;

  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  initial begin
    rst_n = 0;
    repeat (10) @(posedge clk);
    rst_n = 1;
  end

  axi_lite_if axi_if (
    .ACLK(clk),
    .ARESETn(rst_n)
  );

  axi_lite_fifo_buffer_top dut (
    .ACLK(clk),
    .ARESETn(rst_n),

    .S_AXI_AWADDR (axi_if.awaddr),
    .S_AXI_AWVALID(axi_if.awvalid),
    .S_AXI_AWREADY(axi_if.awready),

    .S_AXI_WDATA  (axi_if.wdata),
    .S_AXI_WSTRB  (axi_if.wstrb),
    .S_AXI_WVALID (axi_if.wvalid),
    .S_AXI_WREADY (axi_if.wready),

    .S_AXI_BRESP  (axi_if.bresp),
    .S_AXI_BVALID (axi_if.bvalid),
    .S_AXI_BREADY (axi_if.bready),

    .S_AXI_ARADDR (axi_if.araddr),
    .S_AXI_ARVALID(axi_if.arvalid),
    .S_AXI_ARREADY(axi_if.arready),

    .S_AXI_RDATA  (axi_if.rdata),
    .S_AXI_RRESP  (axi_if.rresp),
    .S_AXI_RVALID (axi_if.rvalid),
    .S_AXI_RREADY (axi_if.rready),

    .irq(irq)
  );

  initial begin
    uvm_config_db#(virtual axi_lite_if)::set(null, "*", "vif", axi_if);
    run_test();
  end

endmodule
