class axi_fifo_base_test extends uvm_test;

  `uvm_component_utils(axi_fifo_base_test)

  axi_fifo_env env;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = axi_fifo_env::type_id::create("env", this);
  endfunction

endclass
