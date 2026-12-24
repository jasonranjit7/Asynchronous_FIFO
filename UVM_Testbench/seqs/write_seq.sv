class write_sequence extends uvm_sequence#(write_item);
  `uvm_object_utils(write_sequence)
  
  int num = 30;
  
  function new(string name = "write_sequence");
    super.new(name);
  endfunction
 
  virtual task body();



  req = write_item::type_id::create("req");
  start_item(req);
  if (!req.randomize() with { w_en == 1; d_in == 8'hFF; })
  `uvm_error("RND", "Failed to randomize 0xFF write")
  finish_item(req);

  req = write_item::type_id::create("req");
  start_item(req);
  if (!req.randomize() with { w_en == 1; d_in == 8'h00; })
    `uvm_error("RND", "Failed to randomize 0x00 write")
  finish_item(req);
    // Back-to-back writes to push FIFO to full
    repeat (20) begin
      req = write_item::type_id::create("req");
      start_item(req);
      if (!req.randomize() with { w_en == 1; })
        `uvm_error("RND", "Failed to randomize active write_item")
      finish_item(req);
    end

  // Hold idle while full (targets wr_cg.cross_wr_full.idle_x_full)
  repeat (4) begin
    req = write_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { w_en == 0; })
      `uvm_error("RND", "Failed to randomize idle write_item")
    finish_item(req);
  end

  // All ones driven
  repeat (20) begin
    req = write_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { d_in == '1; })
      `uvm_error("RND", "Failed to randomize active write_item")
    finish_item(req);
  end

  // All zeros driven
  repeat (20) begin
    req = write_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { d_in == '0; })
      `uvm_error("RND", "Failed to randomize active write_item")
    finish_item(req);
  end

  // Constrained-random traffic (drains/refills to wrap b_wr_ptr[3])
  repeat (num) begin
    req = write_item::type_id::create("req");
    start_item(req);
    if (!req.randomize())
      `uvm_error("RND", "Failed to randomize write_item")
    finish_item(req);
    end
  endtask
endclass
      