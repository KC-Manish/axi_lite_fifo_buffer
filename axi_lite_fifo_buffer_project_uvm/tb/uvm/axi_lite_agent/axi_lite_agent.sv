class axi_lite_agent extends uvm_agent;

  `uvm_component_utils(axi_lite_agent)

  axi_lite_sequencer seqr;
  axi_lite_driver    drv;
  axi_lite_monitor   mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    seqr = axi_lite_sequencer::type_id::create("seqr", this);
    drv  = axi_lite_driver   ::type_id::create("drv",  this);
    mon  = axi_lite_monitor  ::type_id::create("mon",  this);
  endfunction

  function void connect_phase(uvm_phase phase);
    drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction

endclass
