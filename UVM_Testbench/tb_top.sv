`timescale 1ns/1ps

`include "uvm_macros.svh"
import uvm_pkg::*;
`include "fifo_pkg.sv"
`include "interface.sv"
`include "sva_module/sva_module.sv"
`include "../design/fifo_top.v"
import fifo_pkg::*;

module top_tb();
  
  bit w_clk=0;
  bit r_clk=0;
  bit reset=0;
  
  always #10 r_clk = ~r_clk; 
  always #7 w_clk = ~w_clk;  
  
  initial begin
    reset = 1;
    #25;
    reset = 0;
  end
  
  
  
  my_interface intf(.rclk(r_clk), .wclk(w_clk), .rst(reset));
  
  initial begin
    $dumpfile("image.vcd");
    $dumpvars(0);
    uvm_config_db#(virtual my_interface)::set(null,"*","vif",intf);
    run_test("my_test");
  end
  
  fifo_top DUT(.wclk(w_clk),
               .rclk(r_clk),
               .rst(reset),
               .w_en(intf.w_en),
               .r_en(intf.r_en),
               .d_in(intf.d_in),
               .d_out(intf.d_out),
               .empty(intf.empty),
               .full(intf.full)
              );
  
  bind async_fifo sva_module sva_checker(
    .wclk(wclk),
    .rclk(rclk),
    .wrst(rst),
    .r_rst(rst),
    .w_en(w_en),
    .r_en(r_en),
    .d_in(d_in),
    .d_out(d_out),
    .full(full),
    .empty(empty),
    .b_wr_ptr(b_wr_ptr),
    .b_rd_ptr(b_rd_ptr),
    .g_wr_ptr(g_wr_ptr),
    .g_rd_ptr(g_rd_ptr),
    .g_rd_ptr_sync(g_rd_ptr_sync),
    .g_wr_ptr_sync(g_wr_ptr_sync)
  );

endmodule
