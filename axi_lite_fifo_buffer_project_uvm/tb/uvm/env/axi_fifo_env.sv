class axi_fifo_env extends uvm_env;

  `uvm_component_utils(axi_fifo_env)

  axi_lite_agent axi_agent;
  axi_fifo_scoreboard sb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    axi_agent = axi_lite_agent::type_id::create("axi_agent", this);
    sb = axi_fifo_scoreboard::type_id::create("sb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    axi_agent.mon.ap.connect(sb.axi_imp);
  endfunction

endclass
