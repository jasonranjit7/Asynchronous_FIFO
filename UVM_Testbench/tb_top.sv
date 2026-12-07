`timescale 1ns/1ps

`include "uvm_macros.svh"
//import uvm_pkg::*;
`include "fifo_pkg.sv"
`include "interface.sv"

import fifo_pkg::*;

module top_tb();
  
  bit wclk=0;
  bit rclk=0;
  bit rst=0;
  
  always #10 rclk = ~rclk; 
  always #7 wclk = ~wclk;  
  
  initial begin
    rst = 1;
    #25;
    rst = 0;
  end
  
  
  
  my_interface intf(.rclk(rclk), .wclk(wclk), .rst(rst));
  
  initial begin
    $dumpfile("image.vcd");
    $dumpvars(0);
    uvm_config_db#(virtual my_interface)::set(null,"*","vif",intf);
    run_test("my_test");
  end
  
  fifo_top DUT(.wclk(intf.wclk),
               .rclk(intf.rclk),
               .rst(intf.rst),
               .w_en(intf.w_en),
               .r_en(intf.r_en),
               .d_in(intf.d_in),
               .d_out(intf.d_out),
               .empty(intf.empty),
               .full(intf.full)
              );
  
  bind fifo_top sva_module sva_checker(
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
    .b_wr_ptr(fifo.b_wr_ptr),
    .b_rd_ptr(fifo.b_rd_ptr),
    .g_wr_ptr(fifo.g_wr_ptr),
    .g_rd_ptr(fifo.g_rd_ptr),
    .g_rd_ptr_sync(fifo.g_rd_ptr_sync),
    .g_wr_ptr_sync(fifo.g_wr_ptr_sync)
  );

endmodule
