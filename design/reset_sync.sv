module reset_sync (
  input  wire clk,
  input  wire async_rst,   // single active-high reset from wrapper/top
  output wire sync_rst     // active-high, async assert / sync deassert
);
  reg ff1, ff2;

`ifdef FORMAL
  initial begin
    ff1 = 1'b1;
    ff2 = 1'b1;
  end
`endif

  always @(posedge clk or posedge async_rst) begin
    if (async_rst) begin
      ff1 <= 1'b1;
      ff2 <= 1'b1;
    end else begin
      ff1 <= 1'b0;
      ff2 <= ff1;
    end
  end

  assign sync_rst = ff2;
endmodule