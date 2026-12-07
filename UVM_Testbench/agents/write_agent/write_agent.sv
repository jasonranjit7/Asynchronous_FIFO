class write_agent extends uvm_agent;
  `uvm_component_utils(write_agent)
  
  uvm_sequencer#(write_item) w_seqr;
  write_driver w_drv;
  write_monitor w_mon;
  
  function new(string name = "write_agent", uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    w_mon = write_monitor::type_id::create("w_mon", this);
    if(get_is_active() == UVM_ACTIVE) begin
      `uvm_info("WR AGENT", "Agent active", UVM_HIGH)
      w_seqr = uvm_sequencer#(write_item)::type_id::create("w_seqr", this);
      w_drv = write_driver::type_id::create("w_drv", this);
    end
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if(get_is_active() == UVM_ACTIVE) begin
      w_drv.seq_item_port.connect(w_seqr.seq_item_export);
    end
  endfunction
endclass