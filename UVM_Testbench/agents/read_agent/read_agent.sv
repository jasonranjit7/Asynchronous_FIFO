class read_agent extends uvm_agent;
  `uvm_component_utils(read_agent)
  
  uvm_sequencer#(read_item) r_seqr;
  read_driver r_drv;
  read_monitor r_mon;
  
  function new(string name = "read_agent", uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    r_mon = read_monitor::type_id::create("r_mon", this);
    if(get_is_active() == UVM_ACTIVE) begin
      `uvm_info("RD AGENT", "Agent active", UVM_HIGH)
      r_seqr = uvm_sequencer#(read_item)::type_id::create("r_seqr", this);
      r_drv = read_driver::type_id::create("r_drv", this);
    end
  endfunction
  
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if(get_is_active() == UVM_ACTIVE) begin
      r_drv.seq_item_port.connect(r_seqr.seq_item_export);
    end
  endfunction
endclass