class axi_lite_driver extends uvm_driver #(axi_lite_item);

  `uvm_component_utils(axi_lite_driver)

  virtual axi_lite_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif)) begin
      `uvm_fatal("NOVIF", "axi_lite_if not found")
    end
  endfunction

  task run_phase(uvm_phase phase);
    reset_bus();

    forever begin
      seq_item_port.get_next_item(req);

      if (req.cmd == axi_lite_item::AXI_WRITE) begin
        axi_write(req.addr, req.data, req.strb, req.resp);
      end else begin
        axi_read(req.addr, req.rdata, req.resp);
      end

      seq_item_port.item_done();
    end
  endtask

  task reset_bus();
    vif.awaddr  <= '0;
    vif.awvalid <= 1'b0;
    vif.wdata   <= '0;
    vif.wstrb   <= '0;
    vif.wvalid  <= 1'b0;
    vif.bready  <= 1'b0;
    vif.araddr  <= '0;
    vif.arvalid <= 1'b0;
    vif.rready  <= 1'b0;

    @(posedge vif.ACLK);
    wait(vif.ARESETn == 1'b1);
  endtask

  task axi_write(input bit [31:0] addr,
                 input bit [31:0] data,
                 input bit [3:0]  strb,
                 output bit [1:0] resp);

    fork
      begin
        @(posedge vif.ACLK);
        vif.awaddr  <= addr;
        vif.awvalid <= 1'b1;
        wait(vif.awready);
        @(posedge vif.ACLK);
        vif.awvalid <= 1'b0;
      end

      begin
        @(posedge vif.ACLK);
        vif.wdata  <= data;
        vif.wstrb  <= strb;
        vif.wvalid <= 1'b1;
        wait(vif.wready);
        @(posedge vif.ACLK);
        vif.wvalid <= 1'b0;
      end
    join

    vif.bready <= 1'b1;
    wait(vif.bvalid);
    resp = vif.bresp;
    @(posedge vif.ACLK);
    vif.bready <= 1'b0;
  endtask

  task axi_read(input bit [31:0] addr,
                output bit [31:0] data,
                output bit [1:0] resp);

    @(posedge vif.ACLK);
    vif.araddr  <= addr;
    vif.arvalid <= 1'b1;
    wait(vif.arready);
    @(posedge vif.ACLK);
    vif.arvalid <= 1'b0;

    vif.rready <= 1'b1;
    wait(vif.rvalid);
    data = vif.rdata;
    resp = vif.rresp;
    @(posedge vif.ACLK);
    vif.rready <= 1'b0;
  endtask

endclass
