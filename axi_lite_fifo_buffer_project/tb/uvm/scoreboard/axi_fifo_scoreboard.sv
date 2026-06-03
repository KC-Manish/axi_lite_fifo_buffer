class axi_fifo_scoreboard extends uvm_component;

  `uvm_component_utils(axi_fifo_scoreboard)

  uvm_analysis_imp #(axi_lite_item, axi_fifo_scoreboard) axi_imp;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    axi_imp = new("axi_imp", this);
  endfunction

  function void write(axi_lite_item item);
    `uvm_info("SB", $sformatf("Observed %s addr=0x%08x data=0x%08x",
              item.cmd.name(), item.addr, item.data), UVM_MEDIUM)
  endfunction

endclass
