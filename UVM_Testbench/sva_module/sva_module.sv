module sva_module #(
  parameter int WIDTH     = 8,
  parameter int DEPTH     = 8,
  parameter int PTR_WIDTH = $clog2(DEPTH) + 1
) (
  input logic wclk,
  input logic rclk,
  input logic r_rst,
  input logic wrst,

  input logic                 w_en,
  input logic                 r_en,
  input logic [WIDTH-1:0]     d_in,
  input logic [WIDTH-1:0]     d_out,
  input logic                 full,
  input logic                 empty,

  input logic [PTR_WIDTH-1:0] g_rd_ptr,
  input logic [PTR_WIDTH-1:0] g_rd_ptr_s1,   // stage-1 FF output of w_sync
  input logic [PTR_WIDTH-1:0] g_rd_ptr_sync,
  input logic [PTR_WIDTH-1:0] g_wr_ptr,
  input logic [PTR_WIDTH-1:0] g_wr_ptr_s1,   // stage-1 FF output of r_sync
  input logic [PTR_WIDTH-1:0] g_wr_ptr_sync,
  input logic [PTR_WIDTH-1:0] b_rd_ptr,
  input logic [PTR_WIDTH-1:0] b_wr_ptr
);

  localparam logic [PTR_WIDTH-1:0] ZERO_PTR  = {PTR_WIDTH{1'b0}};
  localparam logic [PTR_WIDTH-1:0] ONE       = {{(PTR_WIDTH-1){1'b0}}, 1'b1};
  localparam logic [PTR_WIDTH-1:0] FULL_MASK = (ONE << (PTR_WIDTH - 1)) | (ONE << (PTR_WIDTH - 2));

  logic w_past_valid, r_past_valid;

  always_ff @(posedge rclk or posedge r_rst) begin
    if (r_rst)
      r_past_valid <= 1'b0;
    else
      r_past_valid <= 1'b1;
  end

  always_ff @(posedge wclk or posedge wrst) begin
    if (wrst)
      w_past_valid <= 1'b0;
    else
      w_past_valid <= 1'b1;
  end

  // Both synchronizer stages must match the source pointer so stale
  // pre-reset values cannot shift out right as ptrs_synced goes high.
  wire ptrs_synced = (g_wr_ptr == g_wr_ptr_s1) && (g_wr_ptr_s1 == g_wr_ptr_sync) &&
                     (g_rd_ptr == g_rd_ptr_s1) && (g_rd_ptr_s1 == g_rd_ptr_sync);

`ifdef FORMAL
  bit w_init_done    = 1'b0;
  bit r_init_done    = 1'b0;
  bit was_in_wrst    = 1'b0;
  bit was_in_rrst    = 1'b0;
  bit w_flag_settled = 1'b0;
  bit r_flag_settled = 1'b0;

  bit [PTR_WIDTH-1:0] w_prev_b_wr_ptr = {PTR_WIDTH{1'b0}};
  bit [PTR_WIDTH-1:0] w_prev_g_wr_ptr = {PTR_WIDTH{1'b0}};
  bit                 w_prev_full     = 1'b0;
  bit                 w_prev_w_en     = 1'b0;
  bit                 w_prev_wrst     = 1'b1;

  bit [PTR_WIDTH-1:0] r_prev_b_rd_ptr = {PTR_WIDTH{1'b0}};
  bit [PTR_WIDTH-1:0] r_prev_g_rd_ptr = {PTR_WIDTH{1'b0}};
  bit                 r_prev_empty    = 1'b1;
  bit                 r_prev_r_en     = 1'b0;
  bit                 r_prev_rrst     = 1'b1;

  always @(posedge wclk) begin
    w_init_done     <= 1'b1;
    was_in_wrst     <= wrst;
    w_prev_b_wr_ptr <= b_wr_ptr;
    w_prev_g_wr_ptr <= g_wr_ptr;
    w_prev_full     <= full;
    w_prev_w_en     <= w_en;
    w_prev_wrst     <= wrst;
  end

  always @(posedge rclk) begin
    r_init_done     <= 1'b1;
    was_in_rrst     <= r_rst;
    r_prev_b_rd_ptr <= b_rd_ptr;
    r_prev_g_rd_ptr <= g_rd_ptr;
    r_prev_empty    <= empty;
    r_prev_r_en     <= r_en;
    r_prev_rrst     <= r_rst;
  end

  // Clear settled flags asynchronously on reset so inter-clock reset
  // pulses cannot leave stale flags marked as settled.
  always @(posedge wclk or posedge wrst) begin
    if (wrst)
      w_flag_settled <= 1'b0;
    else
      w_flag_settled <= ptrs_synced;
  end

  always @(posedge rclk or posedge r_rst) begin
    if (r_rst)
      r_flag_settled <= 1'b0;
    else
      r_flag_settled <= ptrs_synced;
  end

  // All invariants checked continuously so k-induction cannot stall clocks
  // across steps 0..k-1 and fail on a single rising edge at step k.
  always @(*) begin
    // Shared reset wire in wrapper: keep both domains on the same reset
    assume (wrst == r_rst);

    // Mid-run shared resets allowed:
    if (!w_init_done) assume (wrst  == 1'b1);
    if (!r_init_done) assume (r_rst == 1'b1);

    // Gray encoding holds at every instant (both domains async-reset to 0)
    assert (g_wr_ptr == ((b_wr_ptr >> 1) ^ b_wr_ptr));
    assert (g_rd_ptr == ((b_rd_ptr >> 1) ^ b_rd_ptr));

    // Async reset checks
    if (wrst)
      assert (!full && b_wr_ptr == ZERO_PTR && g_wr_ptr == ZERO_PTR);
    if (r_rst)
      assert (empty && b_rd_ptr == ZERO_PTR && g_rd_ptr == ZERO_PTR);

    // Write pointer progression & Gray-code step checks
    if (w_past_valid && !wrst && !w_prev_wrst) begin
      if (w_prev_full && w_prev_w_en)
        assert ((b_wr_ptr == w_prev_b_wr_ptr) && (g_wr_ptr == w_prev_g_wr_ptr));
      if (!w_prev_full && w_prev_w_en)
        assert (b_wr_ptr == (w_prev_b_wr_ptr + ONE));
      assert ($onehot0(g_wr_ptr ^ w_prev_g_wr_ptr));
    end

    // Read pointer progression & Gray-code step checks
    if (r_past_valid && !r_rst && !r_prev_rrst) begin
      if (r_prev_empty && r_prev_r_en)
        assert ((b_rd_ptr == r_prev_b_rd_ptr) && (g_rd_ptr == r_prev_g_rd_ptr));
      if (!r_prev_empty && r_prev_r_en)
        assert (b_rd_ptr == (r_prev_b_rd_ptr + ONE));
      assert ($onehot0(g_rd_ptr ^ r_prev_g_rd_ptr));
    end

    // 1-step inductive invariants closing full/empty
    if (!wrst && w_flag_settled)
      assert (full  == (g_wr_ptr == (g_rd_ptr_sync ^ FULL_MASK)));
    if (!r_rst && r_flag_settled)
      assert (empty == (g_rd_ptr == g_wr_ptr_sync));

    // Mutual exclusion when synchronized and settled
    if (!wrst && !r_rst && ptrs_synced && w_flag_settled && r_flag_settled)
      assert (!(full && empty));
  end

  // Covers remain clocked (all 6 reachable)
  always @(posedge wclk) begin
    if (!wrst) begin
      cover (full);
      cover (full && w_en);
      cover (w_past_valid && $past(b_wr_ptr[PTR_WIDTH-1]) && !b_wr_ptr[PTR_WIDTH-1]);
    end
    cover (w_init_done && !was_in_wrst && wrst);
  end

  always @(posedge rclk) begin
    if (!r_rst) begin
      cover (empty);
      cover (empty && r_en);
    end
  end

`else
  // Clocked procedural assertions/covers for Verilator & commercial simulators
  logic was_in_wrst, was_in_rrst;
  logic w_flag_settled, r_flag_settled;

  always_ff @(posedge wclk) begin
    was_in_wrst <= wrst;
  end

  always_ff @(posedge rclk) begin
    was_in_rrst <= r_rst;
  end

  always_ff @(posedge wclk or posedge wrst) begin
    if (wrst)
      w_flag_settled <= 1'b0;
    else
      w_flag_settled <= ptrs_synced;
  end

  always_ff @(posedge rclk or posedge r_rst) begin
    if (r_rst)
      r_flag_settled <= 1'b0;
    else
      r_flag_settled <= ptrs_synced;
  end

  always_ff @(posedge wclk) begin
    if (w_past_valid || was_in_wrst) begin
      assert (g_wr_ptr == ((b_wr_ptr >> 1) ^ b_wr_ptr))
        else $error("[SVA] - Invalid Gray encoding on g_wr_ptr: bin=%b gray=%b", b_wr_ptr, g_wr_ptr);
    end

    if (was_in_wrst && wrst) begin
      assert (!full && b_wr_ptr == ZERO_PTR && g_wr_ptr == ZERO_PTR)
        else $error("SVA ERROR, WRITE_RST FAILED!");
    end

    if (w_past_valid && !wrst) begin
      if ($past(full && w_en)) begin
        assert ((b_wr_ptr == $past(b_wr_ptr)) && (g_wr_ptr == $past(g_wr_ptr)))
          else $error("[SVA] - write pointer changed when full: %b -> %b", $past(b_wr_ptr), b_wr_ptr);
      end

      if ($past(!full && w_en)) begin
        assert (b_wr_ptr == ($past(b_wr_ptr) + ONE))
          else $error("[SVA] - Error in write pointer increment: %b -> %b", $past(b_wr_ptr), b_wr_ptr);
      end

      assert ($onehot0(g_wr_ptr ^ $past(g_wr_ptr)))
        else $error("[SVA] - Multi-bit Gray transition on g_wr_ptr: %b -> %b", $past(g_wr_ptr), g_wr_ptr);
    end

    if (!wrst && w_flag_settled) begin
      assert (full == (g_wr_ptr == (g_rd_ptr_sync ^ FULL_MASK)))
        else $error("[SVA] - Stale full flag when settled: full=%b g_wr=%b g_rd_sync=%b", full, g_wr_ptr, g_rd_ptr_sync);
    end

    if (!wrst && !r_rst && ptrs_synced && w_flag_settled && r_flag_settled) begin
      assert (!(full && empty))
        else $error("FIFO is simultaneously FULL and EMPTY!");
    end

    if (!wrst) begin
      cover (full);
      cover (full && w_en);
      cover (w_past_valid && $past(b_wr_ptr[PTR_WIDTH-1]) && !b_wr_ptr[PTR_WIDTH-1]);
    end
    cover (wrst && !empty);
  end

  always_ff @(posedge rclk) begin
    if (r_past_valid || was_in_rrst) begin
      assert (g_rd_ptr == ((b_rd_ptr >> 1) ^ b_rd_ptr))
        else $error("[SVA] - Invalid Gray encoding on g_rd_ptr: bin=%b gray=%b", b_rd_ptr, g_rd_ptr);
    end

    if (was_in_rrst && r_rst) begin
      assert (empty && b_rd_ptr == ZERO_PTR && g_rd_ptr == ZERO_PTR)
        else $error("SVA ERROR, READ_RST FAILED!");
    end

    if (r_past_valid && !r_rst) begin
      if ($past(empty && r_en)) begin
        assert ((b_rd_ptr == $past(b_rd_ptr)) && (g_rd_ptr == $past(g_rd_ptr)))
          else $error("[SVA] - read pointer changed when empty: %b -> %b", $past(b_rd_ptr), b_rd_ptr);
      end

      if ($past(!empty && r_en)) begin
        assert (b_rd_ptr == ($past(b_rd_ptr) + ONE))
          else $error("[SVA] - Error in read pointer increment: %b -> %b", $past(b_rd_ptr), b_rd_ptr);
      end

      assert ($onehot0(g_rd_ptr ^ $past(g_rd_ptr)))
        else $error("[SVA] - Multi-bit Gray transition on g_rd_ptr: %b -> %b", $past(g_rd_ptr), g_rd_ptr);
    end

    if (!r_rst && r_flag_settled) begin
      assert (empty == (g_rd_ptr == g_wr_ptr_sync))
        else $error("[SVA] - Stale empty flag when settled: empty=%b g_rd=%b g_wr_sync=%b", empty, g_rd_ptr, g_wr_ptr_sync);
    end

    if (!r_rst && !wrst && ptrs_synced && w_flag_settled && r_flag_settled) begin
      assert (!(full && empty))
        else $error("FIFO is simultaneously FULL and EMPTY!");
    end

    if (!r_rst) begin
      cover (empty);
      cover (empty && r_en);
    end
  end
`endif

endmodule