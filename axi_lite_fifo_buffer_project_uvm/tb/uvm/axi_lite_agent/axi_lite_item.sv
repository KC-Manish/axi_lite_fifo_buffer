class axi_lite_item extends uvm_sequence_item;

  typedef enum {AXI_READ, AXI_WRITE} axi_cmd_e;

  rand axi_cmd_e cmd;
  rand bit [31:0] addr;
  rand bit [31:0] data;
  rand bit [3:0]  strb;

  bit [31:0] rdata;
  bit [1:0]  resp;

  `uvm_object_utils_begin(axi_lite_item)
    `uvm_field_enum(axi_cmd_e, cmd, UVM_ALL_ON)
    `uvm_field_int(addr,  UVM_ALL_ON)
    `uvm_field_int(data,  UVM_ALL_ON)
    `uvm_field_int(strb,  UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_field_int(resp,  UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "axi_lite_item");
    super.new(name);
    strb = 4'hF;
  endfunction

endclass
