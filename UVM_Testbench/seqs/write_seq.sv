class write_sequence extends uvm_sequence#(write_item);
  `uvm_object_utils(write_sequence)
  
  int i;
  
  function new(string name = "write_sequence");
    super.new(name);
  endfunction
 
  virtual task body();
    i = 3;
    repeat(10) begin
      if(i==0) begin
        req = write_item::type_id::create("req");
        wait_for_grant();
        assert(req.randomize());
        send_request(req);
        wait_for_item_done();
      end
      else if(i==1) begin
        req = write_item::type_id::create("req");
        start_item(req);
        assert(req.randomize());
        finish_item(req);
      end
      else if(i==2) begin
        `uvm_do(req)
      end
      else begin
        `uvm_do_with(req, {req.w_en == 1;})
      end
    end
  endtask
endclass
      