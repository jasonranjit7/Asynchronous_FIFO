class read_sequence extends uvm_sequence#(read_item);
  `uvm_object_utils(read_sequence)
  
  int num = 30;
  
  function new(string name = "read_sequence");
    super.new(name);
  endfunction
 
  virtual task body();
    repeat(num) begin
    // Idle cycle 1
    req = read_item::type_id::create("req");
    start_item(req);
    if (!req.randomize() with { r_en == 0; })
      `uvm_error("RND", "Failed to randomize idle read_item")
    finish_item(req);

    // Unconstrained random cycle
    req = read_item::type_id::create("req");
    start_item(req);
    if (!req.randomize())
      `uvm_error("RND", "Failed to randomize read_item")
    finish_item(req);
    end
  endtask
endclass
      