package axi_fifo_tb_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  `include "axi_lite_item.sv"
  `include "axi_lite_sequencer.sv"
  `include "axi_lite_driver.sv"
  `include "axi_lite_monitor.sv"
  `include "axi_lite_agent.sv"

  `include "axi_fifo_scoreboard.sv"
  `include "axi_fifo_env.sv"

  `include "axi_lite_base_seq.sv"
  `include "axi_fifo_smoke_seq.sv"

  `include "axi_fifo_base_test.sv"
  `include "axi_fifo_smoke_test.sv"

endpackage
