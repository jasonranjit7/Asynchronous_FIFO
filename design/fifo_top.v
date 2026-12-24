`include "../design/async_fifo.v"
`include "../design/read_ptr_handler.v"
`include "../design/write_ptr_handler.v"

module fifo_top #(parameter WIDTH=8,DEPTH=8)
  (input logic wclk,
   input logic rclk,
   input logic rst, //common rst
   input logic w_en,
   input logic r_en,
   input logic [WIDTH-1:0] d_in,
   output logic [WIDTH-1:0] d_out,
   output logic empty,full); 

  //  logic wrst_sync, r_rst_sync;

  //  reset_sync u_wrst_sync (
  //   .clk       (wclk),
  //   .async_rst (rst),
  //   .sync_rst  (wrst_sync)
  // );

  // reset_sync u_rrst_sync (
  //   .clk       (rclk),
  //   .async_rst (rst),
  //   .sync_rst  (r_rst_sync)
  // );
  
  async_fifo #(.WIDTH(WIDTH), .DEPTH(DEPTH))
  fifo(.wclk(wclk), .wrst(wrst_sync),
       .rclk(rclk), .r_rst(r_rst_sync),
       .w_en(w_en), .r_en(r_en),
       .d_in(d_in), .d_out(d_out),
       .empty(empty),
       .full(full)
      );
  
endmodule
  
  
