module buffer_mem #(
  parameter int DATA_WIDTH = 32,
  parameter int DEPTH      = 256,
  localparam int ADDR_W    = $clog2(DEPTH)
)(
  input  logic                  clk,

  input  logic                  wr_en,
  input  logic [ADDR_W-1:0]     wr_addr,
  input  logic [DATA_WIDTH-1:0] wr_data,

  input  logic                  rd_en,
  input  logic [ADDR_W-1:0]     rd_addr,
  output logic [DATA_WIDTH-1:0] rd_data
);

  logic [DATA_WIDTH-1:0] mem [DEPTH];

  always_ff @(posedge clk) begin
    if (wr_en) begin
      mem[wr_addr] <= wr_data;
    end

    if (rd_en) begin
      rd_data <= mem[rd_addr];
    end
  end

endmodule
