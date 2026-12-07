interface my_interface(input rclk, input wclk, input rst);

  logic w_en;
  logic r_en;
  logic [7:0] d_in;
  logic [7:0] d_out;
  logic empty,full;
  
  clocking cb_w @(posedge wclk);
    default input #1step output #1;
    output w_en, d_in;
    input full;
  endclocking
  
  clocking cb_r @(posedge rclk);
    default input #1step output #1;
    output r_en;
    input d_out, empty;
  endclocking
    
  
  function void display();
    `uvm_info("INT", $sformatf("r_en = %b, w_en = %b, d_in = %b ,d_out = %d, full = %b, empty = %b", r_en, w_en, d_in, d_out, full, empty), UVM_MEDIUM)
  endfunction
  
endinterface
  