class write_monitor extends uvm_monitor;
  `uvm_component_utils(write_monitor)
  
  write_item req;
  
  virtual my_interface vif;
  
  uvm_analysis_port#(write_item) mon_exp;
  
  function new(string name = "write_monitor", uvm_component parent);
    super.new(name, parent);
  endfunction
  
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon_exp = new("mon_exp", this);
    if(!uvm_config_db#(virtual my_interface)::get(this,"","vif",vif))
      begin
        `uvm_fatal("MON", "couldnt get vif")
      end
  endfunction
  
  task run_phase(uvm_phase phase);
    `uvm_info("MON", "starting receiving results from dut", UVM_DEBUG)
    wait(vif.rst == 0);
    forever begin
      @(negedge vif.wclk);
      if (!vif.rst) begin
        req = write_item::type_id::create("req");
        //vif.display();
        req.w_en = vif.w_en;
        req.d_in = vif.d_in;
        req.full = vif.full;
        mon_exp.write(req);
      end
      
    end
  endtask
  
endclass