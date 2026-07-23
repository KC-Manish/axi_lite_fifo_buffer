`include "axi_lite_fifo_buffer_pkg.sv"

module axi_lite_fifo_buffer_top #(
  parameter int ADDR_WIDTH = axi_lite_fifo_buffer_pkg::ADDR_WIDTH,
  parameter int DATA_WIDTH = axi_lite_fifo_buffer_pkg::DATA_WIDTH,
  parameter int FIFO_DEPTH = axi_lite_fifo_buffer_pkg::FIFO_DEPTH,
  parameter int MEM_DEPTH  = axi_lite_fifo_buffer_pkg::MEM_DEPTH
)(
  input  logic                    ACLK,
  input  logic                    ARESETn,

  input  logic [ADDR_WIDTH-1:0]   S_AXI_AWADDR,
  input  logic                    S_AXI_AWVALID,
  output logic                    S_AXI_AWREADY,

  input  logic [DATA_WIDTH-1:0]   S_AXI_WDATA,
  input  logic [DATA_WIDTH/8-1:0] S_AXI_WSTRB,
  input  logic                    S_AXI_WVALID,
  output logic                    S_AXI_WREADY,

  output logic [1:0]              S_AXI_BRESP,
  output logic                    S_AXI_BVALID,
  input  logic                    S_AXI_BREADY,

  input  logic [ADDR_WIDTH-1:0]   S_AXI_ARADDR,
  input  logic                    S_AXI_ARVALID,
  output logic                    S_AXI_ARREADY,

  output logic [DATA_WIDTH-1:0]   S_AXI_RDATA,
  output logic [1:0]              S_AXI_RRESP,
  output logic                    S_AXI_RVALID,
  input  logic                    S_AXI_RREADY,

  output logic                    irq
);

  import axi_lite_fifo_buffer_pkg::*;

  localparam int FIFO_COUNT_W = $clog2(FIFO_DEPTH+1);
  localparam int MEM_ADDR_W   = $clog2(MEM_DEPTH);

  typedef enum logic [1:0] {
    ST_IDLE,
    ST_FIFO_TO_MEM,
    ST_MEM_TO_FIFO,
    ST_DONE
  } fsm_state_e;

  fsm_state_e state_q, state_d;

  logic [DATA_WIDTH-1:0] control_q;
  logic [DATA_WIDTH-1:0] status_q;
  logic [DATA_WIDTH-1:0] buf_addr_q;
  logic [DATA_WIDTH-1:0] buf_length_q;
  logic [DATA_WIDTH-1:0] irq_status_q;

  logic [DATA_WIDTH-1:0] awaddr_q;
  logic [DATA_WIDTH-1:0] araddr_q;
  logic                  aw_seen_q;
  logic                  w_seen_q;
  logic [DATA_WIDTH-1:0] wdata_q;
  logic [DATA_WIDTH/8-1:0] wstrb_q;

  logic                  fifo_push;
  logic                  fifo_pop;
  logic [DATA_WIDTH-1:0] fifo_wdata;
  logic [DATA_WIDTH-1:0] fifo_rdata;
  logic                  fifo_full;
  logic                  fifo_empty;
  logic [FIFO_COUNT_W-1:0] fifo_level;
  logic                  fifo_clear;

  logic                  mem_wr_en;
  logic [MEM_ADDR_W-1:0] mem_wr_addr;
  logic [DATA_WIDTH-1:0] mem_wr_data;
  logic                  mem_rd_en;
  logic [MEM_ADDR_W-1:0] mem_rd_addr;
  logic [DATA_WIDTH-1:0] mem_rd_data;

  logic [DATA_WIDTH-1:0] transfer_count_q;
  logic                  start_pulse;
  logic                  mode_q;
  logic                  busy_q;
  logic                  done_q;
  logic                  overflow_q;
  logic                  underflow_q;
  logic                  invalid_length_q;

  assign mode_q = control_q[1];
  assign fifo_clear = control_q[2];

  assign status_q[0] = busy_q;
  assign status_q[1] = done_q;
  assign status_q[2] = fifo_full;
  assign status_q[3] = fifo_empty;
  assign status_q[4] = overflow_q;
  assign status_q[5] = underflow_q;
  assign status_q[6] = invalid_length_q;
  assign status_q[DATA_WIDTH-1:7] = '0;

  assign irq = control_q[3] && (irq_status_q != '0);

  // Simple AXI-Lite ready behavior.
  assign S_AXI_AWREADY = !aw_seen_q && !S_AXI_BVALID;
  assign S_AXI_WREADY  = !w_seen_q  && !S_AXI_BVALID;
  assign S_AXI_ARREADY = !S_AXI_RVALID;

  assign S_AXI_BRESP = 2'b00; // OKAY
  assign S_AXI_RRESP = 2'b00; // OKAY

  wire aw_hs = S_AXI_AWVALID && S_AXI_AWREADY;
  wire w_hs  = S_AXI_WVALID  && S_AXI_WREADY;
  wire b_hs  = S_AXI_BVALID  && S_AXI_BREADY;
  wire ar_hs = S_AXI_ARVALID && S_AXI_ARREADY;
  wire r_hs  = S_AXI_RVALID  && S_AXI_RREADY;

  assign start_pulse = aw_seen_q && w_seen_q &&
                       (awaddr_q[7:0] == REG_CONTROL) &&
                       wdata_q[0];

  sync_fifo #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(FIFO_DEPTH)
  ) u_fifo (
    .clk   (ACLK),
    .rst_n (ARESETn),
    .clear (fifo_clear),

    .push  (fifo_push),
    .wdata (fifo_wdata),
    .full  (fifo_full),

    .pop   (fifo_pop),
    .rdata (fifo_rdata),
    .empty (fifo_empty),

    .level (fifo_level)
  );

  buffer_mem #(
    .DATA_WIDTH(DATA_WIDTH),
    .DEPTH(MEM_DEPTH)
  ) u_mem (
    .clk     (ACLK),

    .wr_en   (mem_wr_en),
    .wr_addr (mem_wr_addr),
    .wr_data (mem_wr_data),

    .rd_en   (mem_rd_en),
    .rd_addr (mem_rd_addr),
    .rd_data (mem_rd_data)
  );

  always_comb begin
    fifo_push   = 1'b0;
    fifo_pop    = 1'b0;
    fifo_wdata  = '0;

    mem_wr_en   = 1'b0;
    mem_wr_addr = buf_addr_q[MEM_ADDR_W-1:0] + transfer_count_q[MEM_ADDR_W-1:0];
    mem_wr_data = fifo_rdata;

    mem_rd_en   = 1'b0;
    mem_rd_addr = buf_addr_q[MEM_ADDR_W-1:0] + transfer_count_q[MEM_ADDR_W-1:0];

    state_d = state_q;

    unique case (state_q)
      ST_IDLE: begin
        if (start_pulse && (buf_length_q != 0)) begin
          if (mode_q == 1'b0) begin
            state_d = ST_FIFO_TO_MEM;
          end else begin
            state_d = ST_MEM_TO_FIFO;
          end
        end
      end

      ST_FIFO_TO_MEM: begin
        if (!fifo_empty) begin
          fifo_pop = 1'b1;
          mem_wr_en = 1'b1;
        end

        if (transfer_count_q == (buf_length_q - 1)) begin
          state_d = ST_DONE;
        end
      end

      ST_MEM_TO_FIFO: begin
        if (!fifo_full) begin
          mem_rd_en = 1'b1;
          fifo_push = 1'b1;
          fifo_wdata = mem_rd_data;
        end

        if (transfer_count_q == (buf_length_q - 1)) begin
          state_d = ST_DONE;
        end
      end

      ST_DONE: begin
        state_d = ST_IDLE;
      end

      default: begin
        state_d = ST_IDLE;
      end
    endcase
  end

  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      aw_seen_q <= 1'b0;
      w_seen_q  <= 1'b0;
      awaddr_q  <= '0;
      wdata_q   <= '0;
      wstrb_q   <= '0;
      S_AXI_BVALID <= 1'b0;
    end else begin
      if (aw_hs) begin
        aw_seen_q <= 1'b1;
        awaddr_q <= S_AXI_AWADDR;
      end

      if (w_hs) begin
        w_seen_q <= 1'b1;
        wdata_q <= S_AXI_WDATA;
        wstrb_q <= S_AXI_WSTRB;
      end

      if (aw_seen_q && w_seen_q && !S_AXI_BVALID) begin
        S_AXI_BVALID <= 1'b1;
        aw_seen_q <= 1'b0;
        w_seen_q <= 1'b0;
      end else if (b_hs) begin
        S_AXI_BVALID <= 1'b0;
      end
    end
  end

  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      S_AXI_RVALID <= 1'b0;
      S_AXI_RDATA  <= '0;
    end else begin
      if (ar_hs) begin
        S_AXI_RVALID <= 1'b1;
        araddr_q <= S_AXI_ARADDR;

        unique case (S_AXI_ARADDR[7:0])
          REG_CONTROL:    S_AXI_RDATA <= control_q;
          REG_STATUS:     S_AXI_RDATA <= status_q;
          REG_FIFO_RDATA: S_AXI_RDATA <= fifo_empty ? '0 : fifo_rdata;
          REG_FIFO_LEVEL: S_AXI_RDATA <= {{(DATA_WIDTH-FIFO_COUNT_W){1'b0}}, fifo_level};
          REG_BUF_ADDR:   S_AXI_RDATA <= buf_addr_q;
          REG_BUF_LENGTH: S_AXI_RDATA <= buf_length_q;
          REG_IRQ_STATUS: S_AXI_RDATA <= irq_status_q;
          default:        S_AXI_RDATA <= '0;
        endcase
      end else if (r_hs) begin
        S_AXI_RVALID <= 1'b0;
      end
    end
  end

  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      control_q <= '0;
      buf_addr_q <= '0;
      buf_length_q <= '0;
      irq_status_q <= '0;
      overflow_q <= 1'b0;
      underflow_q <= 1'b0;
      invalid_length_q <= 1'b0;
    end else begin
      if (aw_seen_q && w_seen_q && !S_AXI_BVALID) begin
        unique case (awaddr_q[7:0])
          REG_CONTROL: begin
            control_q <= wdata_q;
            if (wdata_q[0] && (buf_length_q == 0)) begin
              invalid_length_q <= 1'b1;
              irq_status_q[2] <= 1'b1;
            end
          end

          REG_FIFO_WDATA: begin
            if (fifo_full) begin
              overflow_q <= 1'b1;
              irq_status_q[1] <= 1'b1;
            end
          end

          REG_BUF_ADDR: begin
            buf_addr_q <= wdata_q;
          end

          REG_BUF_LENGTH: begin
            buf_length_q <= wdata_q;
          end

          REG_IRQ_STATUS: begin
            irq_status_q <= irq_status_q & ~wdata_q;
          end

          default: begin
          end
        endcase
      end

      if (ar_hs && S_AXI_ARADDR[7:0] == REG_FIFO_RDATA && fifo_empty) begin
        underflow_q <= 1'b1;
        irq_status_q[1] <= 1'b1;
      end

      if (state_q == ST_DONE) begin
        irq_status_q[0] <= 1'b1;
      end
    end
  end

  // CPU FIFO write/read side.
  always_comb begin
    // Defaults already driven above by FSM.
    if (aw_seen_q && w_seen_q && !S_AXI_BVALID && awaddr_q[7:0] == REG_FIFO_WDATA && !fifo_full) begin
      fifo_push = 1'b1;
      fifo_wdata = wdata_q;
    end

    if (ar_hs && S_AXI_ARADDR[7:0] == REG_FIFO_RDATA && !fifo_empty) begin
      fifo_pop = 1'b1;
    end
  end

  always_ff @(posedge ACLK or negedge ARESETn) begin
    if (!ARESETn) begin
      state_q <= ST_IDLE;
      transfer_count_q <= '0;
      busy_q <= 1'b0;
      done_q <= 1'b0;
    end else begin
      state_q <= state_d;

      done_q <= 1'b0;

      if (state_q == ST_IDLE && state_d != ST_IDLE) begin
        transfer_count_q <= '0;
        busy_q <= 1'b1;
      end else if ((state_q == ST_FIFO_TO_MEM && !fifo_empty) ||
                   (state_q == ST_MEM_TO_FIFO && !fifo_full)) begin
        transfer_count_q <= transfer_count_q + 1'b1;
      end

      if (state_q == ST_DONE) begin
        busy_q <= 1'b0;
        done_q <= 1'b1;
      end
    end
  end

endmodule
