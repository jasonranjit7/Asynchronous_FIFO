module sva_module(
  
  input logic wclk,
  input logic rclk,
  input logic r_rst,
  input logic wrst,
  
  input logic w_en,
  input logic r_en,
  input logic [7:0] d_in,
  input logic [7:0] d_out,
  input logic full,
  input logic empty,
  
  input logic [3:0] g_rd_ptr,
  input logic [3:0] g_rd_ptr_sync,
  input logic [3:0] g_wr_ptr,
  input logic [3:0] g_wr_ptr_sync,
  input logic [3:0] b_rd_ptr,
  input logic [3:0] b_wr_ptr
);
  
  logic w_past_valid, r_past_valid;
  
  always_ff@(posedge rclk or posedge r_rst) begin
    if(r_rst) begin
      r_past_valid<=1'b0;
    end
    else
      r_past_valid<= 1'b1;
  end
  
  always_ff@(posedge wclk or posedge wrst) begin
    if(wrst) begin
      w_past_valid<=1'b0;
    end
    else
      w_past_valid<= 1'b1;
  end
  
  //pointer checks
  property wr_ptr_no_inc;
    @(posedge wclk) disable iff(wrst)
    (full && w_en) |=> ($stable(b_wr_ptr) && $stable(g_wr_ptr))
  endproperty
  
  assert_wr_ptr_no_inc: assert property(wr_ptr_no_inc)
    else
      begin
        $error("[SVA] - write pointer changed when full: %b -> %b",
               $past(b_wr_ptr), b_wr_ptr);
      end
    
  property rd_ptr_no_inc;
    @(posedge rclk) disable iff(r_rst)
    (empty && r_en) |=> ($stable(b_rd_ptr) && $stable(g_rd_ptr))
  endproperty
  
  assert_rd_ptr_no_inc: assert property(rd_ptr_no_inc)
    else
      begin
        $error("[SVA] - read pointer changed when empty: %b -> %b",
               $past(b_rd_ptr), b_rd_ptr);
      end
  
  
  property rd_ptr_inc;
    @(posedge rclk) disable iff(r_rst)
    (!empty && r_en) |=> (b_rd_ptr == ($past(b_rd_ptr)+1'b1))
  endproperty
  
  assert_rd_ptr_inc: assert property(rd_ptr_inc)
    else
      begin
        $error("[SVA]- Error in read pointer increment: %b -> %b",
               $past(b_rd_ptr), b_rd_ptr);
      end
  
  property wr_ptr_inc;
    @(posedge wclk) disable iff(wrst)
    (!full && w_en) |=> (b_wr_ptr == ($past(b_wr_ptr)+1'b1))
  endproperty
  
  assert_wr_ptr_inc: assert property(wr_ptr_inc)
    else
      begin
        $error("[SVA] - Error in write pointer increment: %b -> %b",
               $past(b_wr_ptr), b_wr_ptr);
      end
  
  
  //Gray Pointer transition check
  property g_wr_ptr_1bit;
    @(posedge wclk) disable iff(wrst)
    w_past_valid |-> $onehot0(g_wr_ptr^$past(g_wr_ptr))
  endproperty
  
  assert_g_wr_ptr_1bit: assert property(g_wr_ptr_1bit)
    else
      begin
        $error("[SVA] -  Multi-bit Gray transition on g_wr_ptr: %b -> %b",
               $past(g_wr_ptr), g_wr_ptr);
      end
  
  property g_rd_ptr_1bit;
    @(posedge rclk) disable iff(r_rst)
    r_past_valid |-> $onehot0(g_rd_ptr^$past(g_rd_ptr))
  endproperty
  
  assert_g_rd_ptr_1bit: assert property(g_rd_ptr_1bit)
    else
      begin
        $error("[SVA] , Multi-bit Gray transition on g_rd_ptr: %b -> %b",
               $past(g_rd_ptr), g_rd_ptr);
      end
    
  
  
  //Reset Recovery Checks
  property write_rst;
    @(posedge wclk)
    wrst |-> (!full && b_wr_ptr == 0 && g_wr_ptr == 0 )
  endproperty
  
  assert_write_rst: assert property (write_rst) begin
  end
    else begin
      $error("SVA ERROR, WRITE_RST FAILED!");
    end
  
  
  property read_rst;
    @(posedge rclk)
    r_rst |-> (empty && b_rd_ptr == 0 && g_rd_ptr == 0 )
  endproperty
  
  assert_read_rst: assert property (read_rst) begin
  end
    else begin
      $error("SVA ERROR, READ_RST FAILED!");
    end
    
  //mutex
  assert_never_both_flags: assert property 
    (@(posedge rclk) disable iff (r_rst) !(full && empty)) 
  else
    $error("FIFO is simultaneously FULL and EMPTY!");
    
    
  cover_full_flag  : cover property (@(posedge wclk) disable iff (wrst) full);
  cover_empty_flag : cover property (@(posedge rclk) disable iff (r_rst) empty);
  
  
endmodule
