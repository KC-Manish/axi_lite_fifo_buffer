class axi_fifo_smoke_test extends axi_fifo_base_test;

  `uvm_component_utils(axi_fifo_smoke_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  task run_phase(uvm_phase phase);
    axi_fifo_smoke_seq seq;

    phase.raise_objection(this);

    seq = axi_fifo_smoke_seq::type_id::create("seq");
    seq.start(env.axi_agent.seqr);

    phase.drop_objection(this);
  endtask

endclass
