module sync_fifo #(
  parameter int DATA_WIDTH = 32,
  parameter int DEPTH      = 16,
  localparam int ADDR_W    = $clog2(DEPTH),
  localparam int COUNT_W   = $clog2(DEPTH+1)
)(
  input  logic                  clk,
  input  logic                  rst_n,
  input  logic                  clear,

  input  logic                  push,
  input  logic [DATA_WIDTH-1:0] wdata,
  output logic                  full,

  input  logic                  pop,
  output logic [DATA_WIDTH-1:0] rdata,
  output logic                  empty,

  output logic [COUNT_W-1:0]    level
);

  logic [DATA_WIDTH-1:0] mem [DEPTH];
  logic [ADDR_W-1:0] wr_ptr;
  logic [ADDR_W-1:0] rd_ptr;

  assign full  = (level == DEPTH);
  assign empty = (level == 0);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      level  <= '0;
      rdata  <= '0;
    end else if (clear) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      level  <= '0;
      rdata  <= '0;
    end else begin
      unique case ({push && !full, pop && !empty})
        2'b10: begin
          mem[wr_ptr] <= wdata;
          wr_ptr <= wr_ptr + 1'b1;
          level <= level + 1'b1;
        end

        2'b01: begin
          rdata <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1'b1;
          level <= level - 1'b1;
        end

        2'b11: begin
          mem[wr_ptr] <= wdata;
          wr_ptr <= wr_ptr + 1'b1;
          rdata <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1'b1;
        end

        default: begin
          // no operation
        end
      endcase
    end
  end

endmodule
