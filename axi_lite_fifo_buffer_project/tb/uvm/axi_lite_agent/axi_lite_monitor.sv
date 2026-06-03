class axi_lite_monitor extends uvm_component;

  `uvm_component_utils(axi_lite_monitor)

  virtual axi_lite_if vif;
  uvm_analysis_port #(axi_lite_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "axi_lite_if not found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    axi_lite_item item;

    forever begin
      @(posedge vif.ACLK);

      if (vif.awvalid && vif.awready) begin
        item = axi_lite_item::type_id::create("mon_write_addr");
        item.cmd = axi_lite_item::AXI_WRITE;
        item.addr = vif.awaddr;
        ap.write(item);
      end

      if (vif.arvalid && vif.arready) begin
        item = axi_lite_item::type_id::create("mon_read_addr");
        item.cmd = axi_lite_item::AXI_READ;
        item.addr = vif.araddr;
        ap.write(item);
      end
    end
  endtask

endclass
