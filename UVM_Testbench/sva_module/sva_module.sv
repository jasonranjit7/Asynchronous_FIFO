module sva_module (
  input logic wclk,
  input logic rclk,
  input logic r_rst,
  input logic wrst,

  input logic       w_en,
  input logic       r_en,
  input logic [7:0] d_in,
  input logic [7:0] d_out,
  input logic       full,
  input logic       empty,

  input logic [3:0] g_rd_ptr,
  input logic [3:0] g_rd_ptr_sync,
  input logic [3:0] g_wr_ptr,
  input logic [3:0] g_wr_ptr_sync,
  input logic [3:0] b_rd_ptr,
  input logic [3:0] b_wr_ptr
);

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

`ifdef FORMAL
  bit w_init_done    = 1'b0;
  bit r_init_done    = 1'b0;
  bit was_in_wrst    = 1'b0;
  bit was_in_rrst    = 1'b0;
  bit w_flag_settled = 1'b0;
  bit r_flag_settled = 1'b0;

  wire ptrs_synced = (g_wr_ptr == g_wr_ptr_sync) && (g_rd_ptr == g_rd_ptr_sync);

  always @(posedge wclk) begin
    w_init_done    <= 1'b1;
    was_in_wrst    <= wrst;
    w_flag_settled <= !wrst && ptrs_synced;
  end

  always @(posedge rclk) begin
    r_init_done    <= 1'b1;
    was_in_rrst    <= r_rst;
    r_flag_settled <= !r_rst && ptrs_synced;
  end

  always @(*) begin
    if (!w_init_done) assume (wrst  == 1'b1);
    if (!r_init_done) assume (r_rst == 1'b1);
  end

  // Write-domain formal assertions and covers
  always @(posedge wclk) begin
    assert (g_wr_ptr == ((b_wr_ptr >> 1) ^ b_wr_ptr));

    if (was_in_wrst && wrst) begin
      assert (!full && b_wr_ptr == 4'd0 && g_wr_ptr == 4'd0);
    end

    if (w_past_valid && !wrst) begin
      if ($past(full && w_en))
        assert ((b_wr_ptr == $past(b_wr_ptr)) && (g_wr_ptr == $past(g_wr_ptr)));

      if ($past(!full && w_en))
        assert (b_wr_ptr == ($past(b_wr_ptr) + 4'd1));

      assert ($onehot0(g_wr_ptr ^ $past(g_wr_ptr)));
    end

    if (!wrst && !r_rst && ptrs_synced && w_flag_settled && r_flag_settled) begin
      assert (!(full && empty));
    end

    if (!wrst) begin
      cover (full);
      cover (full && w_en);
      cover (w_past_valid && $past(b_wr_ptr[3]) && !b_wr_ptr[3]);
    end
    cover (wrst && !empty);
  end

  // Read-domain formal assertions and covers
  always @(posedge rclk) begin
    assert (g_rd_ptr == ((b_rd_ptr >> 1) ^ b_rd_ptr));

    if (was_in_rrst && r_rst) begin
      assert (empty && b_rd_ptr == 4'd0 && g_rd_ptr == 4'd0);
    end

    if (r_past_valid && !r_rst) begin
      if ($past(empty && r_en))
        assert ((b_rd_ptr == $past(b_rd_ptr)) && (g_rd_ptr == $past(g_rd_ptr)));

      if ($past(!empty && r_en))
        assert (b_rd_ptr == ($past(b_rd_ptr) + 4'd1));

      assert ($onehot0(g_rd_ptr ^ $past(g_rd_ptr)));
    end

    if (!r_rst && !wrst && ptrs_synced && w_flag_settled && r_flag_settled) begin
      assert (!(full && empty));
    end

    if (!r_rst) begin
      cover (empty);
      cover (empty && r_en);
    end
  end

`else
  // Concurrent SVA for Verilator / VCS / Xcelium / Questa
  assert_wr_ptr_no_inc: assert property (
    @(posedge wclk) disable iff (wrst)
    (full && w_en) |=> ($stable(b_wr_ptr) && $stable(g_wr_ptr))
  ) else $error("[SVA] - write pointer changed when full: %b -> %b", $past(b_wr_ptr), b_wr_ptr);

  assert_rd_ptr_no_inc: assert property (
    @(posedge rclk) disable iff (r_rst)
    (empty && r_en) |=> ($stable(b_rd_ptr) && $stable(g_rd_ptr))
  ) else $error("[SVA] - read pointer changed when empty: %b -> %b", $past(b_rd_ptr), b_rd_ptr);

  assert_rd_ptr_inc: assert property (
    @(posedge rclk) disable iff (r_rst)
    (!empty && r_en) |=> (b_rd_ptr == ($past(b_rd_ptr) + 1'b1))
  ) else $error("[SVA] - Error in read pointer increment: %b -> %b", $past(b_rd_ptr), b_rd_ptr);

  assert_wr_ptr_inc: assert property (
    @(posedge wclk) disable iff (wrst)
    (!full && w_en) |=> (b_wr_ptr == ($past(b_wr_ptr) + 1'b1))
  ) else $error("[SVA] - Error in write pointer increment: %b -> %b", $past(b_wr_ptr), b_wr_ptr);

  assert_g_wr_ptr_1bit: assert property (
    @(posedge wclk) disable iff (wrst)
    w_past_valid |-> $onehot0(g_wr_ptr ^ $past(g_wr_ptr))
  ) else $error("[SVA] - Multi-bit Gray transition on g_wr_ptr: %b -> %b", $past(g_wr_ptr), g_wr_ptr);

  assert_g_rd_ptr_1bit: assert property (
    @(posedge rclk) disable iff (r_rst)
    r_past_valid |-> $onehot0(g_rd_ptr ^ $past(g_rd_ptr))
  ) else $error("[SVA] - Multi-bit Gray transition on g_rd_ptr: %b -> %b", $past(g_rd_ptr), g_rd_ptr);

  assert_write_rst: assert property (
    @(posedge wclk)
    (w_past_valid && wrst) |-> (!full && b_wr_ptr == 0 && g_wr_ptr == 0)
  ) else $error("SVA ERROR, WRITE_RST FAILED!");

  assert_read_rst: assert property (
    @(posedge rclk)
    (r_past_valid && r_rst) |-> (empty && b_rd_ptr == 0 && g_rd_ptr == 0)
  ) else $error("SVA ERROR, READ_RST FAILED!");

  assert_never_both_flags: assert property (
    @(posedge rclk) disable iff (r_rst || wrst)
    !(full && empty)
  ) else $error("FIFO is simultaneously FULL and EMPTY!");

  cover_full_flag:        cover property (@(posedge wclk) disable iff (wrst)  full);
  cover_empty_flag:       cover property (@(posedge rclk) disable iff (r_rst) empty);
  cover_overflow_stress:  cover property (@(posedge wclk) disable iff (wrst)  (full && w_en));
  cover_underflow_stress: cover property (@(posedge rclk) disable iff (r_rst) (empty && r_en));
  cover_wptr_wraparound:  cover property (@(posedge wclk) disable iff (wrst)
                                          w_past_valid && $past(b_wr_ptr[3]) && !b_wr_ptr[3]);
  cover_mid_stream_reset: cover property (@(posedge wclk) (wrst && !empty));
`endif

endmodule